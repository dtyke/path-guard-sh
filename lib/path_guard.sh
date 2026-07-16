# shellcheck shell=bash
# Shared helpers for PATH Guard. Sourced by bin/path-guard and the tests.

PG_PARTS=()

pg_trim() {
    local value=$1
    value=${value#"${value%%[![:space:]]*}"}
    value=${value%"${value##*[![:space:]]}"}
    printf '%s' "$value"
}

pg_config_get() {
    local file=$1 key=$2 line value
    [ -r "$file" ] || return 1
    while IFS= read -r line; do
        case $line in
            "$key":*)
                value=${line#*:}
                value=${value%%#*}
                value=$(pg_trim "$value")
                value=${value#\"}
                value=${value%\"}
                printf '%s' "$value"
                return 0
                ;;
        esac
    done < "$file"
    return 1
}

pg_split() {
    local list=$1 separator=$2
    local old_ifs=$IFS
    PG_PARTS=()
    IFS=$separator
    set -f
    # shellcheck disable=SC2206
    PG_PARTS=($list)
    set +f
    IFS=$old_ifs
}

pg_ignored() {
    local entry=$1 ignore=$2 item
    local -a ignored
    [ -n "$ignore" ] || return 1
    pg_split "$ignore" ":"
    ignored=("${PG_PARTS[@]}")
    for item in "${ignored[@]}"; do
        [ -n "$item" ] && [ "$item" = "$entry" ] && return 0
    done
    return 1
}

pg_dedup() {
    local list=$1 separator=$2 ignore=$3 part out="" seen=" "
    local -a parts
    pg_split "$list" "$separator"
    parts=("${PG_PARTS[@]}")
    for part in "${parts[@]}"; do
        [ -n "$part" ] || continue
        case $seen in
            *" $part "*) continue ;;
        esac
        pg_ignored "$part" "$ignore" && continue
        seen="$seen$part "
        if [ -z "$out" ]; then
            out=$part
        else
            out="$out$separator$part"
        fi
    done
    printf '%s' "$out"
}

pg_removed_count() {
    local list=$1 separator=$2 ignore=$3 part total=0 kept=0 cleaned
    local -a parts
    pg_split "$list" "$separator"
    parts=("${PG_PARTS[@]}")
    for part in "${parts[@]}"; do
        [ -n "$part" ] && total=$((total + 1))
    done
    cleaned=$(pg_dedup "$list" "$separator" "$ignore")
    pg_split "$cleaned" "$separator"
    kept=${#PG_PARTS[@]}
    printf '%s' $((total - kept))
}

pg_missing_dirs() {
    local list=$1 separator=$2 part
    local -a parts
    pg_split "$list" "$separator"
    parts=("${PG_PARTS[@]}")
    for part in "${parts[@]}"; do
        [ -n "$part" ] || continue
        [ -d "$part" ] || printf '%s\n' "$part"
    done
}

pg_count() {
    local list=$1 separator=$2 part total=0
    local -a parts
    pg_split "$list" "$separator"
    parts=("${PG_PARTS[@]}")
    for part in "${parts[@]}"; do
        [ -n "$part" ] && total=$((total + 1))
    done
    printf '%s' "$total"
}
