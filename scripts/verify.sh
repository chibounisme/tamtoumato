#!/bin/bash
set -euo pipefail

dir=${1:-dist/release}
name=tamtoumato-macOS-arm64
work=$(mktemp -d "${TMPDIR:-/tmp}/tamtoumato.XXXXXXXX")
mounted=false
cleanup() {
    if "$mounted"; then
        hdiutil detach -quiet "$work/volume" || exit 1
    fi
    rm -rf "$work"
}
trap cleanup EXIT

verify_app() {
    local app=$1
    codesign --verify --strict --verbose "$app"
    cmp Info.plist "$app/Contents/Info.plist"
    cmp Resources/AppIcon.icns "$app/Contents/Resources/AppIcon.icns"
    cmp Resources/Tomato.pdf "$app/Contents/Resources/Tomato.pdf"
    diff -r -x .DS_Store Resources/Breaks "$app/Contents/Resources/Breaks"
    cmp LICENSE "$app/Contents/Resources/LICENSE"
    test -x "$app/Contents/MacOS/tamtoumato"
    lipo "$app/Contents/MacOS/tamtoumato" -verify_arch arm64
}

(cd "$dir" && shasum -a 256 -c SHA256SUMS)
ditto -x -k "$dir/$name.zip" "$work/zip"
verify_app "$work/zip/tamtoumato.app"

hdiutil verify -quiet "$dir/$name.dmg"
hdiutil attach -quiet -readonly -nobrowse -mountpoint "$work/volume" "$dir/$name.dmg"
mounted=true
test "$(readlink "$work/volume/Applications")" = /Applications
cmp Resources/InstallerLayout "$work/volume/.DS_Store"
verify_app "$work/volume/tamtoumato.app"
cmp "$work/zip/tamtoumato.app/Contents/MacOS/tamtoumato" \
    "$work/volume/tamtoumato.app/Contents/MacOS/tamtoumato"
echo "Verified both macOS packages."
