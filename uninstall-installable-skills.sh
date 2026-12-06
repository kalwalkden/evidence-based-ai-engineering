#!/usr/bin/env bash

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: uninstall-installable-skills.sh [--dry-run]

Remove skill symlinks pointing into this checkout from ~/.codex/skills,
~/.claude/skills, and ~/.cursor/skills. Use --dry-run to preview removals.
EOF
}

dry_run=false
case "$#:${1:-}" in
  0:) ;;
  1:--dry-run) dry_run=true ;;
  1:-h|1:--help) usage; exit 0 ;;
  *) usage >&2; exit 2 ;;
esac

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
shopt -s dotglob nullglob

for destination_root in "$HOME/.codex/skills" "$HOME/.claude/skills" "$HOME/.cursor/skills"; do
  for candidate in "$destination_root"/*; do
    [[ -L "$candidate" ]] || continue

    # The installer writes canonical absolute targets. Read the stored target
    # so dangling links from deleted skills can be removed too.
    target="$(readlink "$candidate")"
    [[ "$target" == "$script_dir"/* ]] || continue
    [[ "$target/" != */../* ]] || continue

    if "$dry_run"; then
      printf 'Would remove skill link: %s\n' "$candidate"
    else
      rm -f -- "$candidate"
      printf 'Removed skill link: %s\n' "$candidate"
    fi
  done
done
