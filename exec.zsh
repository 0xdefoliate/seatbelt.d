#!/usr/bin/env zsh
set -e

PROG="$0"

## === UTILITIES ===

function precheck {
    if [ ! -e '/usr/bin/sandbox-exec' ]; then
        printf '%s: sandbox-exec is unavailable (are you running on macOS?)\n' "$PROG" 1>&2
        exit 1
    fi

    return 0
}

## =================

function main {
    local script="${0:A}"
    local dir
    dir="$(dirname "$script")"
    
    local profile_name="$1"
    shift

    local profile_path="$dir"/profiles/"$profile_name".sb

    if [ ! -f "$profile_path" ]; then
        printf '%s: no profile at: %s\n' "$PROG" "$profile_path" 1>&2
        exit 1
    fi

    local profile
    profile="$(cat "$profile_path" | sed 's/%HOME/'"$HOME"'/')"

    sandbox-exec -p "$profile" $@
}

precheck && main "$@"
