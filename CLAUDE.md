# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is a personal scripts repository containing utility shell scripts for common development tasks.

## Architecture

- **Shell Scripts**: Written in zsh with color-coded output for better UX
- **Git Integration**: Scripts are designed to work within git repositories and use `git rev-parse --show-toplevel` to find repo roots
- **Error Handling**: Scripts use `set -e` for fail-fast behavior and provide colored error messages

## Available Scripts

### revert-file.sh
Interactive script to review and revert a file to its previous commit state.

**Usage**: `./revert-file.sh <relative-path-from-repo-root>`

**What it does**:
- Shows the latest 2 commits for the specified file
- Displays the diff of changes in the latest commit
- Prompts for confirmation before reverting
- Handles first-commit files (removes from git tracking but keeps in working directory)
- Automatically creates a commit with message format: `REVERT <original message>`

**Example**: `./revert-file.sh server/types.ts`

## Development Guidelines

- All shell scripts should be executable (`chmod +x`)
- Use zsh shebang: `#!/bin/zsh`
- Include `set -e` for error handling
- Use color codes for output (RED, GREEN, YELLOW, BLUE, NC)
- Provide usage examples in script headers
- Disable git pager when appropriate: `export GIT_PAGER=cat`
