#!/bin/bash
set -euo pipefail

app=dist/tamtoumato.app
name=tamtoumato-macOS-arm64
work=$(mktemp -d dist/package.XXXXXXXX)
trap 'rm -rf "$work"' EXIT

mkdir "$work/image" "$work/release"
ditto "$app" "$work/image/tamtoumato.app"
ln -s /Applications "$work/image/Applications"
cp Resources/InstallerLayout "$work/image/.DS_Store"
# A folder import with diskutil drops the Finder layout on macOS 27.
hdiutil create -quiet -fs HFS+ -format ULFO -volname tamtoumato \
    -srcfolder "$work/image" "$work/release/$name.dmg"
ditto -c -k --sequesterRsrc --keepParent "$app" "$work/release/$name.zip"
(
    cd "$work/release"
    shasum -a 256 "$name.dmg" "$name.zip" > SHA256SUMS
)
mkdir -p dist/release
mv "$work/release/"* dist/release/
