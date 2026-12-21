#!/usr/bin/env bash
# ytplaylistid.sh - extract YouTube IDs from audio/video filenames (with or without brackets).
# group by folder, split into batches of max 49 IDs, print watch_videos links.

set -uo pipefail

# max video id per url is 49 id
MAX_IDS=49
ROOT="${1:-.}"

if [[ ! -d "$ROOT" ]]; then
  echo "Folder not found: $ROOT" >&2
  exit 1
fi

# YouTube ID: exactly 11 chars from [A-Za-z0-9_-].
# Preference order:
#   1) ID inside the last [...] pair
#   2) bare 11-char token delimited by non-ID chars
extract_id() {
  local base="$1" id=""
  id="$(printf '%s\n' "$base" | grep -oE '\[[A-Za-z0-9_-]{11}\]' | tail -n1 | tr -d '[]')"
  if [[ -z "$id" ]]; then
    id="$(printf '%s\n' "$base" \
          | grep -oE '(^|[^A-Za-z0-9_-])[A-Za-z0-9_-]{11}([^A-Za-z0-9_-]|$)' \
          | grep -oE '[A-Za-z0-9_-]{11}' | tail -n1)"
  fi
  printf '%s' "$id"
}

find "$ROOT" -type f \( \
    -iname '*.mp3' -o -iname '*.m4a' -o -iname '*.flac' -o -iname '*.ogg' \
    -o -iname '*.wma' -o -iname '*.opus' -o -iname '*.aac' -o -iname '*.wav' \
    -o -iname '*.mp4' -o -iname '*.mkv' -o -iname '*.webm' -o -iname '*.avi' \
    -o -iname '*.mov' -o -iname '*.m4v' -o -iname '*.flv' -o -iname '*.wmv' \
    -o -iname '*.ts' -o -iname '*.3gp' \
  \) -print0 \
| while IFS= read -r -d '' file; do
    dir="$(dirname "$file")"
    base="$(basename "$file")"
    id="$(extract_id "$base")"
    if [[ -n "$id" ]]; then
      printf '%s\t%s\n' "$dir" "$id"
    fi
  done \
| sort -t $'\t' -k1,1 -k2,2 \
| awk -F'\t' -v max="$MAX_IDS" '
  function flush() {
    if (n == 0) return
    printf "  -- batch %d --\n", batch
    printf "  https://www.youtube.com/watch_videos?video_ids="
    for (i = 1; i <= n; i++) {
      printf "%s%s", (i > 1 ? "," : ""), ids[i]
    }
    printf "\n"
    n = 0
    batch++
  }
  BEGIN { prev = ""; n = 0; batch = 1 }
  {
    dir = $1; id = $2
    if (dir != prev) {
      flush()
      if (prev != "") printf "\n"
      printf "=== %s ===\n", dir
      prev = dir
      batch = 1
    }
    if (n >= max) flush()
    ids[++n] = id
  }
  END {
    flush()
    printf "\n"
  }
'