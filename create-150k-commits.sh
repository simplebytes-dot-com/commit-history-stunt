#!/usr/bin/env bash
set -euo pipefail

TOTAL_COMMITS="${TOTAL_COMMITS:-150000}"
AUTHOR_NAME="${AUTHOR_NAME:-Simplebytes Dot Com}"
AUTHOR_EMAIL="${AUTHOR_EMAIL:-contact@simplebytes.com}"
START_DATE="${START_DATE:-2020-01-01T00:00:00+0000}"
TARGET_FILE="${TARGET_FILE:-commit-log.txt}"

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "error: run this script from inside a git repository" >&2
  exit 1
fi

if ! [[ "$TOTAL_COMMITS" =~ ^[0-9]+$ ]] || [ "$TOTAL_COMMITS" -lt 1 ]; then
  echo "error: TOTAL_COMMITS must be a positive integer" >&2
  exit 1
fi

if [ -n "$(git status --porcelain)" ]; then
  echo "error: working tree is not clean; commit or stash changes before generating history" >&2
  exit 1
fi

if date -u -j -f "%Y-%m-%dT%H:%M:%S%z" "$START_DATE" "+%s" >/dev/null 2>&1; then
  start_epoch="$(date -u -j -f "%Y-%m-%dT%H:%M:%S%z" "$START_DATE" "+%s")"
elif date -u -d "$START_DATE" "+%s" >/dev/null 2>&1; then
  start_epoch="$(date -u -d "$START_DATE" "+%s")"
else
  echo "error: could not parse START_DATE: $START_DATE" >&2
  exit 1
fi

format_epoch_utc() {
  local epoch="$1"

  if TZ=UTC date -r "$epoch" "+%Y-%m-%dT%H:%M:%S+0000" >/dev/null 2>&1; then
    TZ=UTC date -r "$epoch" "+%Y-%m-%dT%H:%M:%S+0000"
  else
    date -u -d "@$epoch" "+%Y-%m-%dT%H:%M:%S+0000"
  fi
}

git config user.name "$AUTHOR_NAME"
git config user.email "$AUTHOR_EMAIL"

touch "$TARGET_FILE"

for ((i = 1; i <= TOTAL_COMMITS; i++)); do
  commit_epoch=$((start_epoch + i - 1))
  commit_date="$(format_epoch_utc "$commit_epoch")"

  printf "%06d %s\n" "$i" "$commit_date" >> "$TARGET_FILE"
  git add "$TARGET_FILE"

  GIT_AUTHOR_NAME="$AUTHOR_NAME" \
  GIT_AUTHOR_EMAIL="$AUTHOR_EMAIL" \
  GIT_AUTHOR_DATE="$commit_date" \
  GIT_COMMITTER_NAME="$AUTHOR_NAME" \
  GIT_COMMITTER_EMAIL="$AUTHOR_EMAIL" \
  GIT_COMMITTER_DATE="$commit_date" \
    git commit -q -m "Commit $i"

  if (( i % 1000 == 0 )); then
    printf "created %d/%d commits\n" "$i" "$TOTAL_COMMITS"
  fi
done

printf "created %d commits from %s, one second apart\n" "$TOTAL_COMMITS" "$START_DATE"
