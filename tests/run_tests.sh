#!/usr/bin/env bash
set -u
set -o pipefail

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
# shellcheck source=../lib/path_guard.sh
. "$ROOT_DIR/lib/path_guard.sh"

checks=0
failures=0

assert_eq() {
    local label=$1 expected=$2 actual=$3
    checks=$((checks + 1))
    if [ "$expected" = "$actual" ]; then
        printf 'ok   %s\n' "$label"
    else
        failures=$((failures + 1))
        printf 'FAIL %s\n  expected: %s\n  actual:   %s\n' "$label" "$expected" "$actual"
    fi
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/alpha" "$tmp/beta"

assert_eq "dedup keeps first occurrence" \
    "$tmp/alpha:$tmp/beta" \
    "$(pg_dedup "$tmp/alpha:$tmp/beta:$tmp/alpha" ":" "")"
assert_eq "dedup drops empty segments" \
    "$tmp/alpha" \
    "$(pg_dedup ":$tmp/alpha::" ":" "")"
assert_eq "ignore list filters entries" \
    "$tmp/beta" \
    "$(pg_dedup "$tmp/alpha:$tmp/beta" ":" "$tmp/alpha")"
assert_eq "missing directories are reported" \
    "$tmp/gone" \
    "$(pg_missing_dirs "$tmp/alpha:$tmp/gone" ":")"
assert_eq "removed count covers duplicates" \
    "1" \
    "$(pg_removed_count "$tmp/alpha:$tmp/alpha" ":" "")"
assert_eq "config lookup reads scalars" \
    "true" \
    "$(pg_config_get "$ROOT_DIR/config/path-guard.yml" warn_missing)"
assert_eq "config lookup misses unknown keys" \
    "" \
    "$(pg_config_get "$ROOT_DIR/config/path-guard.yml" absent_key)"

report=$("$ROOT_DIR/bin/path-guard" --config "$ROOT_DIR/config/path-guard.yml" \
    --path "$tmp/alpha:$tmp/gone" --json) || true
checks=$((checks + 1))
case $report in
    *"\"missing\":[\"$tmp/gone\"]"*)
        printf 'ok   json report lists missing dirs\n'
        ;;
    *)
        failures=$((failures + 1))
        printf 'FAIL json report: %s\n' "$report"
        ;;
esac

printf '%s checks, %s failures\n' "$checks" "$failures"
[ "$failures" -eq 0 ]
