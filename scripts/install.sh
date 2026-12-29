#!/bin/bash
set -euo pipefail

apps="$HOME/Applications"
dest="$apps/tamtoumato.app"
if pgrep -x -u "$(id -u)" tamtoumato >/dev/null; then
    echo "Quit tamtoumato before installing." >&2
    exit 1
fi
if [[ -L "$dest" ]] || [[ -e "$dest" && ! -x "$dest/Contents/MacOS/tamtoumato" ]]; then
    echo "Cannot replace $dest. Move it aside first." >&2
    exit 1
fi

mkdir -p "$apps"
work=$(mktemp -d "$apps/.tamtoumato.XXXXXXXX")
cleanup() {
    if [[ -d "$work/old.app" && ! -e "$dest" ]]; then
        mv "$work/old.app" "$dest" || exit 1
    fi
    rm -rf "$work"
}
trap cleanup EXIT
ditto dist/tamtoumato.app "$work/tamtoumato.app"
codesign --verify --strict "$work/tamtoumato.app"
if [[ -d "$dest" ]]; then
    mv "$dest" "$work/old.app"
fi
mv "$work/tamtoumato.app" "$dest"
echo "Installed $dest"
