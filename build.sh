#!/bin/bash

#  Sync external monitor brightness with daylight cycles via DDC/CI.
#  Copyright (C) 2026 chkndrp
#
#  This program is free software: you can redistribute it and/or modify
#  it under the terms of the GNU General Public License as published by
#  the Free Software Foundation, either version 3 of the License, or
#  (at your option) any later version.
#
#  This program is distributed in the hope that it will be useful,
#  but WITHOUT ANY WARRANTY; without even the implied warranty of
#  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#  GNU General Public License for more details.

set -euo pipefail

test_mode=false
required_commands="glib-compile-schemas zip sed mkdir rm"

log() {
    message="$1"
    exit_code="${2:-}"
    line=""

    while IFS= read -r line; 
        do
            if [ -n "$exit_code" ]; 
                then printf '(x) %s\n' "$line" >&2
                else printf '(x) %s\n' "$line"
            fi
    done <<< "$message"

    if [ -n "$exit_code" ]; 
        then exit "$exit_code"
    fi
}

usage() {
    echo "usage: build.sh [-h,--help] [-t,--test]

Build the extension package. Use --test to install it and launch a
GNOME Shell Wayland test session."
}

case "${1:-}" in
    "")
        ;;
    --test|-t)
        test_mode=true
        ;;
    --help|-h)
        usage
        exit 0
        ;;
    *)
        usage >&2
        log "Unknown option: $1" 2
        ;;
esac

if [ "$test_mode" = true ];
    then required_commands="$required_commands \
        gnome-extensions dbus-run-session gnome-shell"
fi

missing_commands=""
for cmd in $required_commands;
    do command -v "$cmd" >/dev/null 2>&1 || missing_commands="$missing_commands $cmd"
done

if [ -n "$missing_commands" ];
    then log "Required command(s) missing:$missing_commands" 1
fi

if [ ! -d "schemas" ];
    then log 'No "schemas" directory found, did you clone correctly?' 1
fi

if [ ! -f "metadata.json" ];
    then log "No metadata.json file found." 1
fi

version_name=$(sed -n 's/^[[:space:]]*"version-name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' metadata.json)
if [ -z "$version_name" ] || [[ ! "$version_name" =~ ^[-A-Za-z0-9._+]+$ ]];
    then log 'Could not read a valid "version-name" from metadata.json.' 1
fi

log "Compiling schema ..."
glib-compile-schemas schemas/

build_dir="build"
if [ ! -d "$build_dir" ];
    then mkdir -p "$build_dir"
fi

package_file="$build_dir/autoddc-brightness-$version_name.zip"
if [ -f "$package_file" ];
    then
        log "Removing old package: $package_file"
        rm -f "$package_file"
fi

log "Creating ZIP package: $package_file"
zip -r "$package_file" . -x \
    "*.zip" ".git" "./.git/*" "node_modules" "./node_modules/*" "build/" "./build/*" 1>/dev/null

if [ "$test_mode" = true ];
    then
        log "Installing extension forcefully..."
        gnome-extensions install "$package_file" --force

        sleep 3

        log "Running new Wayland shell instance for testing ..."
        dbus-run-session -- gnome-shell --devkit --wayland
fi
