# shellcheck shell=bash
# .profile / .bashrc entry point for PATH Guard.
# Add one line to ~/.profile:
#   . "$HOME/path-guard-sh/profiles/path-guard.sh"

PATH_GUARD_BIN="${PATH_GUARD_BIN:-$HOME/path-guard-sh/bin/path-guard}"

path_guard_refresh() {
    [ -x "$PATH_GUARD_BIN" ] || return 0
    local cleaned
    cleaned=$("$PATH_GUARD_BIN" --print) || return 0
    [ -n "$cleaned" ] || return 0
    PATH=$cleaned
    export PATH
}

path_guard_refresh
