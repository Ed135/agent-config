#!/bin/sh
# Share this repo's skills and global rules with other coding agents via symlinks.
# Safe to re-run. Never overwrites a real file or folder.
set -eu
C="$HOME/.claude"
link() { # link <target> <path>
  if [ -L "$2" ]; then ln -sfn "$1" "$2"; echo "relinked $2"
  elif [ -e "$2" ]; then echo "skip $2 (exists, not a symlink)"
  else mkdir -p "$(dirname "$2")"; ln -s "$1" "$2"; echo "linked $2"; fi
}
# GitHub Copilot CLI: personal skills + user-level instructions
link "$C/skills"    "$HOME/.copilot/skills"
link "$C/CLAUDE.md" "$HOME/.copilot/copilot-instructions.md"
# OpenCode reads ~/.claude/skills natively. It reads ~/.claude/CLAUDE.md only
# when ~/.config/opencode/AGENTS.md does not exist, so nothing to link.
