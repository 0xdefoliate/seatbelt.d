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

function getappdir {
    [ -d /Applications/"$1" ] \
        && { printf '/Applications/%s' "$1" && return }

    [ -d "$HOME"/Applications/"$1" ] \
        && { printf '%s/Applications/%s' "$HOME" "$1" && return }

    return 1
}

## =================

function main {
    local script="${0:A}"
    local dir
    dir="$(dirname "$script")"

    local print_profile_only=no
 
    local profile_name="$1"
    local profile_path="$dir"/profiles/"$profile_name".sb

    if [[ $2 == '--print-profile-only' || $2 == '-P' ]]; then
        print_profile_only=yes
        shift 2
    else
        shift 1
    fi

    if [ ! -f "$profile_path" ]; then
        printf '%s: no profile at: %s\n' "$PROG" "$profile_path" 1>&2
        exit 1
    fi

    case "$profile_name" in
        pycharm)
            appname='PyCharm.app'
            appdir="$(getappdir "$appname")"
            executable="$appdir"/Contents/MacOS/pycharm
            ;;
        *)
            printf '%s: missing entry for "%s"!\n' "$PROG" "$profile_name" 1>&2
            exit 1
    esac

    local profile
    profile="$(cat "$profile_path" | sed 's$%HOME$'"$HOME"'$')"
    profile="$(echo "$profile"     | sed 's$%APP_DIR$'"$appdir"'$')"
    profile="$(echo "$profile"     | sed 's$%APP_NAME$'"$appname"'$')"
    profile="$(echo "$profile"     | sed 's$%PWD$'"$PWD"'$')"
    profile="$(echo "$profile"     | sed 's$%WORKSPACE_DIR$'"$HOME/Workspace"'$')"

    if [[ $print_profile_only == no ]]; then
        '/usr/bin/sandbox-exec' -p "$profile" "$executable" $@
    else
        printf '%s\n' "$profile"
    fi
}

precheck && main "$@"
