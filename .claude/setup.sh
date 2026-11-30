#!/usr/bin/env bash
# Set up the shared Claude Code config on this machine. Safe to run again:
# it never overwrites an existing file.
set -euo pipefail
src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
conflicts=0

link() {
  mkdir -p "$(dirname "$2")"
  if [ -L "$2" ] && [ "$(readlink "$2")" = "$1" ]; then
    echo "ok       $2"
  elif [ -e "$2" ] || [ -L "$2" ]; then
    echo "CONFLICT $2 already exists: merge it into $1, then move it away and run this again" >&2
    conflicts=1
  else
    ln -s "$1" "$2"
    echo "linked   $2"
  fi
}

copy_once() {
  mkdir -p "$(dirname "$2")"
  if [ -e "$2" ] || [ -L "$2" ]; then
    echo "kept     $2"
  else
    cp "$1" "$2"
    echo "created  $2"
  fi
}

ignore() {
  mkdir -p "$(dirname "$ignore_file")"
  touch "$ignore_file"
  if grep -qxF -- "$1" "$ignore_file"; then
    echo "ok       $1 in $ignore_file"
  else
    if [ -s "$ignore_file" ] && [ -n "$(tail -c 1 "$ignore_file")" ]; then echo >> "$ignore_file"; fi
    echo "$1" >> "$ignore_file"
    echo "added    $1 to $ignore_file"
  fi
}

link "$src/CLAUDE.md" "$HOME/.claude/CLAUDE.md"
link "$src/port-guide.md" "$HOME/.claude/port-guide.md"
link "$src/bin/fb-local" "$HOME/.local/bin/fb-local"

# Copied, not linked: Claude Code and its add-ons change settings.json on each machine,
# and PORTS.md names private projects.
copy_once "$src/settings.json" "$HOME/.claude/settings.json"
copy_once "$src/PORTS.template.md" "$HOME/code/PORTS.md"

ignore_file="$(git config --global --path core.excludesFile || true)"
ignore_file="${ignore_file:-${XDG_CONFIG_HOME:-$HOME/.config}/git/ignore}"
ignore "mise.local.toml"
ignore "firebase.local.json"
ignore "**/.claude/settings.local.json"

case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) echo "NOTE     add ~/.local/bin to PATH so fb-local can be found" >&2 ;;
esac
exit "$conflicts"
