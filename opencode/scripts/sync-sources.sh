#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MANIFEST="$ROOT/sources.json"
CACHE_DIR="$ROOT/.cache/sources"
DRY_RUN=false

usage() {
  printf 'Usage: %s [--dry-run]\n' "${0##*/}"
}

if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=true
  shift
fi

if [[ $# -ne 0 ]]; then
  usage >&2
  exit 2
fi

sync_source() {
  local name="$1" repository="$2" ref="$3" source="$4" destination="$5" transform="${6:-}"
  local checkout="$CACHE_DIR/$name" source_path destination_path transform_script

  [[ "$name" =~ ^[A-Za-z0-9._-]+$ ]] || {
    printf 'Invalid source name: %s\n' "$name" >&2
    return 1
  }
  [[ "$source" != /* && "$source" != *".."* ]] || {
    printf 'Invalid source path: %s\n' "$source" >&2
    return 1
  }
  [[ "$destination" != /* && "$destination" != *".."* ]] || {
    printf 'Invalid destination path: %s\n' "$destination" >&2
    return 1
  }

  if [[ ! -d "$checkout/.git" ]]; then
    if "$DRY_RUN"; then
      printf '[dry-run] clone %s -> %s\n' "$repository" "$checkout"
      return 0
    fi
    git clone --no-checkout "$repository" "$checkout"
  fi

  if "$DRY_RUN"; then
    printf '[dry-run] fetch %s (%s), sync %s -> %s\n' "$name" "$ref" "$source" "$destination"
    return 0
  fi

  git -C "$checkout" fetch --depth 1 origin "$ref"
  git -C "$checkout" checkout --detach --force FETCH_HEAD

  source_path="$checkout/$source"
  destination_path="$ROOT/$destination"
  [[ -e "$source_path" ]] || {
    printf 'Source path does not exist: %s\n' "$source_path" >&2
    return 1
  }

  mkdir -p "$destination_path"
  if [[ -d "$source_path" ]]; then
    rsync -a --delete "$source_path/" "$destination_path/"
  else
    mkdir -p "$(dirname "$destination_path")"
    rsync -a "$source_path" "$destination_path"
  fi
  printf 'Synced %s -> %s\n' "$source" "$destination"

  if [[ -n "$transform" ]]; then
    [[ "$transform" != /* && "$transform" != *".."* ]] || {
      printf 'Invalid transform path: %s\n' "$transform" >&2
      return 1
    }
    transform_script="$ROOT/$transform"
    [[ -x "$transform_script" ]] || {
      printf 'Transform not found or not executable: %s\n' "$transform_script" >&2
      return 1
    }
    "$transform_script" "$destination_path"
  fi
}

[[ -f "$MANIFEST" ]] || {
  printf 'Manifest not found: %s\n' "$MANIFEST" >&2
  exit 1
}

jq -e '
  .sources | type == "array" and
  all(.[]; type == "object" and
    (.name | type == "string") and
    (.repository | type == "string") and
    (.ref | type == "string") and
    (.source | type == "string") and
    (.destination | type == "string"))
' "$MANIFEST" > /dev/null || {
  printf 'Invalid manifest: %s\n' "$MANIFEST" >&2
  exit 1
}

mkdir -p "$CACHE_DIR"

while IFS= read -r entry; do
  name="$(jq -r '.name' <<< "$entry")"
  repository="$(jq -r '.repository' <<< "$entry")"
  ref="$(jq -r '.ref' <<< "$entry")"
  source="$(jq -r '.source' <<< "$entry")"
  destination="$(jq -r '.destination' <<< "$entry")"
  transform="$(jq -r '.transform // ""' <<< "$entry")"
  sync_source "$name" "$repository" "$ref" "$source" "$destination" "$transform"
done < <(jq -c '.sources[]' "$MANIFEST")
