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

script_dir=$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
extension_dir="$script_dir/extension"
build_dir="$script_dir/build"

test_mode=false
required_commands="glib-compile-schemas zip sed mkdir rm cp mktemp mv"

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

if [ ! -d "$extension_dir/schemas" ];
    then log 'No "extension/schemas" directory found, did you clone correctly?' 1
fi

if [ ! -f "$extension_dir/metadata.json" ];
    then log "No extension/metadata.json file found." 1
fi

for document in LICENSE CHANGELOG.md README.md;
    do
        if [ ! -f "$script_dir/$document" ];
            then log "Missing required document: $document" 1
        fi
done

version_name=$(sed -n 's/^[[:space:]]*"version-name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$extension_dir/metadata.json")
if [ -z "$version_name" ] || [[ ! "$version_name" =~ ^[-A-Za-z0-9._+]+$ ]];
    then log 'Could not read a valid "version-name" from extension/metadata.json.' 1
fi

mkdir -p "$build_dir"

package_file="$build_dir/gnome-auto-ddcci-brightness-$version_name.zip"
staging_dir=$(mktemp -d "$build_dir/.gnome-auto-ddcci-brightness.XXXXXX")
archive_tmp="$staging_dir/package.zip"

trap 'rm -rf -- "$staging_dir"' EXIT

log "Staging extension package ..."
cp -a "$extension_dir/." "$staging_dir/"
rm -f -- "$staging_dir/package.json" "$staging_dir/eslint.config.js"
cp "$script_dir/LICENSE" "$script_dir/CHANGELOG.md" "$script_dir/README.md" "$staging_dir/"

log "Compiling schema ..."
glib-compile-schemas "$staging_dir/schemas/"

log "Creating ZIP package: $package_file"
(
    cd "$staging_dir"
    zip -r "$archive_tmp" . 1>/dev/null
)
mv -f "$archive_tmp" "$package_file"

if [ "$test_mode" = true ];
    then
        log "Installing extension forcefully..."
        gnome-extensions install "$package_file" --force

        sleep 3

        log "Running new Wayland shell instance for testing ..."
        dbus-run-session -- gnome-shell --devkit --wayland
fi
