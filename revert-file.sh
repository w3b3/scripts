#!/bin/zsh

# Script to review and revert a file to its previous commit state
# Usage: revert-file.sh <relative-path-from-repo-root>

set -e

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Check if file path is provided
if [ -z "$1" ]; then
    echo "${RED}Error: Please provide a file path relative to git repo root${NC}"
    echo "Usage: $0 <relative-path-from-repo-root>"
    echo "Example: $0 server/types.ts"
    exit 1
fi

FILE_PATH="$1"

# Find git repo root
GIT_ROOT=$(git rev-parse --show-toplevel 2>/dev/null)
if [ $? -ne 0 ]; then
    echo "${RED}Error: Not in a git repository${NC}"
    exit 1
fi

# Full path to the file
FULL_FILE_PATH="${GIT_ROOT}/${FILE_PATH}"

# Check if file exists
if [ ! -f "$FULL_FILE_PATH" ]; then
    echo "${RED}Error: File not found: ${FILE_PATH}${NC}"
    exit 1
fi

echo "${BLUE}=== File: ${FILE_PATH} ===${NC}\n"

# Disable git pager for this script
export GIT_PAGER=cat

# Get latest 2 commits for this file
echo "${YELLOW}Latest 2 commits:${NC}"
COMMITS=$(git --no-pager log -2 --format="%H" -- "$FILE_PATH")
COMMIT_COUNT=$(echo "$COMMITS" | wc -l | tr -d ' ')

if [ "$COMMIT_COUNT" -eq 0 ]; then
    echo "${RED}No commits found for this file${NC}"
    exit 1
fi

# Convert commits to array
COMMIT_ARRAY=("${(@f)COMMITS}")
LATEST_COMMIT="${COMMIT_ARRAY[1]}"
PREVIOUS_COMMIT="${COMMIT_ARRAY[2]}"

# Check if this is the file's first commit (no previous commit)
IS_FIRST_COMMIT=false
if [ -z "$PREVIOUS_COMMIT" ]; then
    IS_FIRST_COMMIT=true
fi

# Display commit info
echo ""
echo "${GREEN}[1] Latest commit:${NC}"
git --no-pager log -1 --format="    %h - %s%n    %an, %ar" --color=always "${LATEST_COMMIT}"
echo ""

if [ "$IS_FIRST_COMMIT" = true ]; then
    echo "${YELLOW}⚠ This file was introduced in the latest commit (no previous version exists)${NC}"
    echo ""
else
    echo "${GREEN}[2] Previous commit:${NC}"
    git --no-pager log -1 --format="    %h - %s%n    %an, %ar" --color=always "${PREVIOUS_COMMIT}"
    echo ""
fi

# Show diff of latest commit
echo "${YELLOW}=== Changes in latest commit (what will be reverted) ===${NC}"
git --no-pager diff --color=always "${LATEST_COMMIT}~1" "${LATEST_COMMIT}" -- "$FILE_PATH"
echo ""

# Ask for confirmation
if [ "$IS_FIRST_COMMIT" = true ]; then
    echo "${YELLOW}Do you want to revert ${FILE_PATH}?${NC}"
    echo "This will:"
    echo "  1. Remove the file from git tracking (git rm --cached)"
    echo "  2. Keep the file in your working directory as untracked"
    echo "  3. Create a commit with message: 'REVERT <original message>'"
else
    echo "${YELLOW}Do you want to revert ${FILE_PATH} to the previous commit?${NC}"
    echo "This will:"
    echo "  1. Restore the file to state at commit: ${PREVIOUS_COMMIT:0:7}"
    echo "  2. Stage the change"
    echo "  3. Create a commit with message: 'REVERT <original message>'"
fi
echo ""
read "REPLY?Continue? (y/n): "

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "${RED}Aborted${NC}"
    exit 0
fi

# Get the original commit message
ORIGINAL_MESSAGE=$(git --no-pager log -1 --format="%s" "$LATEST_COMMIT")

# Revert the file
if [ "$IS_FIRST_COMMIT" = true ]; then
    echo "${GREEN}Removing file from git tracking (keeping in working directory)...${NC}"
    git rm --cached "$FILE_PATH"
else
    echo "${GREEN}Reverting file to previous commit...${NC}"
    git checkout "$PREVIOUS_COMMIT" -- "$FILE_PATH"
    git add "$FILE_PATH"
fi

# Create commit
REVERT_MESSAGE="REVERT $ORIGINAL_MESSAGE"
echo "${GREEN}Creating commit with message: ${REVERT_MESSAGE}${NC}"
git commit -m "$REVERT_MESSAGE"

echo ""
echo "${GREEN}✓ Successfully reverted ${FILE_PATH}${NC}"
echo "${BLUE}Original commit:${NC} $(git --no-pager log -1 --format='%h - %s' --color=always $LATEST_COMMIT)"
if [ "$IS_FIRST_COMMIT" = true ]; then
    echo "${BLUE}File is now:${NC} Untracked in working directory"
else
    echo "${BLUE}Reverted to:${NC} $(git --no-pager log -1 --format='%h - %s' --color=always $PREVIOUS_COMMIT)"
fi
echo ""
echo "${YELLOW}New commit created:${NC}"
git --no-pager log -1 --format="%h - %s (%an, %ar)" --color=always
