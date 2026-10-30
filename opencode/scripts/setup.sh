#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OPENCODE_CONFIG_DIR="$HOME/.config/opencode"
RESOURCES=(agents commands memories prompts skills)
FILES=(AGENTS.md tui.json)

link_resource() {
  local resource source destination
  resource="$1"
  source="$ROOT/$resource"
  destination="$OPENCODE_CONFIG_DIR/$resource"

  if [[ -L "$destination" ]]; then
    if [[ "$(readlink "$destination")" == "$source" ]]; then
      printf 'Already linked: %s\n' "$destination"
      return
    fi
    printf 'Refusing to replace existing symlink: %s\n' "$destination" >&2
    return 1
  fi

  if [[ -e "$destination" ]]; then
    if [[ -d "$destination" && -z "$(ls -A "$destination")" ]]; then
      rmdir "$destination"
    else
      printf 'Refusing to replace non-empty path: %s\n' "$destination" >&2
      return 1
    fi
  fi

  ln -s "$source" "$destination"
  printf 'Linked %s -> %s\n' "$destination" "$source"
}

mkdir -p "$OPENCODE_CONFIG_DIR"

for resource in "${RESOURCES[@]}"; do
  link_resource "$resource"
done

for file in "${FILES[@]}"; do
  link_resource "$file"
done
