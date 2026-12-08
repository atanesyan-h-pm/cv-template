#!/bin/sh
# Keep in data/applications/NAME/ only the files that differ from data/base/.
# A file that is the same, byte for byte, moves to data/.dedupe-quarantine/NAME/.
# Nothing is deleted, and Git ignores both folders.
#
#   tools/dedupe-applications.sh --dry-run   # show what would move
#   tools/dedupe-applications.sh             # move it
set -eu
base=data/base
apps=data/applications
quarantine=data/.dedupe-quarantine
mode=${1:-}

[ -d "$base" ] || { echo "No $base folder"; exit 1; }
[ -d "$apps" ] || { echo "No $apps folder"; exit 1; }

for app in "$apps"/*; do
  [ -d "$app" ] || continue
  name=$(basename "$app")
  find "$app" -type f | sort | while IFS= read -r file; do
    rel=${file#"$app/"}
    if [ -f "$base/$rel" ] && cmp -s "$file" "$base/$rel"; then
      echo "same  $name/$rel"
      if [ "$mode" != "--dry-run" ]; then
        mkdir -p "$quarantine/$name/$(dirname "$rel")"
        mv "$file" "$quarantine/$name/$rel"
      fi
    else
      echo "kept  $name/$rel"
    fi
  done
  [ "$mode" = "--dry-run" ] || find "$app" -type d -empty -delete
done
