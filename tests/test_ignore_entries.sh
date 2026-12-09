#!/usr/bin/env bash
set -u
set -o pipefail

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
# shellcheck source=../lib/path_guard.sh
. "$ROOT_DIR/lib/path_guard.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/one" "$tmp/two"

result=$(pg_dedup "$tmp/one:$tmp/two" ":" "$tmp/two")
if [ "$result" = "$tmp/one" ]; then
    printf 'ok   ignore list filters entries\n'
    exit 0
fi
printf 'FAIL ignore list: got %s\n' "$result" >&2
exit 1
