# 🧰 ds's Scripts

> *Because typing the same commands over and over is a form of self-punishment*

A collection of shell scripts that make my dev life less painful, one script at a time.

## What's Inside

### 🔄 revert-file.sh

Ever committed a change and immediately thought "yeah, that was a mistake"? This script is your new best friend.

**What it does:**
- Shows you the last 2 commits for any file
- Displays a nice diff of what you're about to undo
- Asks for confirmation (because we've all been there)
- Automatically creates a commit with `REVERT <original message>`
- Handles first-commit files gracefully (removes from tracking but keeps the file around)

**Usage:**
```bash
./revert-file.sh <relative-path-from-repo-root>
```

**Example:**
```bash
./revert-file.sh server/types.ts
```

**Features:**
- 🎨 Color-coded output (because terminals can be pretty too)
- ⚠️ Clear warnings for risky operations
- 🔍 Shows exactly what will change before you commit
- 🛡️ Fail-fast error handling with `set -e`

## Why These Scripts Exist

I kept doing the same git operations repeatedly and decided my keyboard deserved better. These scripts are opinionated, interactive, and built for my workflow - but feel free to use them if they match yours!

## Design Philosophy

- **Interactive by default**: Scripts ask before doing destructive things
- **Visual feedback**: Colors and symbols make output scannable
- **Git-aware**: Scripts find repo roots automatically with `git rev-parse --show-toplevel`
- **Fail fast**: If something's wrong, we bail out immediately

## Installation

1. Clone this repo somewhere handy:
   ```bash
   git clone <your-repo-url> ~/scripts
   ```

2. Make scripts executable (if they aren't already):
   ```bash
   chmod +x ~/scripts/*.sh
   ```

3. Add to your PATH (optional):
   ```bash
   # Add to your .zshrc or .bashrc
   export PATH="$HOME/scripts:$PATH"
   ```

## Contributing

These are personal scripts, but if you have ideas or improvements, feel free to open an issue or PR!

## License

Do whatever you want with these. No warranty, use at your own risk, etc.

---

*Built with zsh, git, and a healthy dose of developer laziness* ✨
