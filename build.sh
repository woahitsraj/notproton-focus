#!/bin/sh
set -eu
cd "$(dirname "$0")"
root=build/NotProton-Focus
lib="$root/focus/NotProtonFocus.dylib"
app="$root/focus/NotProton Focus.app"
mkdir -p "$app/Contents/MacOS" "$root/plugins" dist
cp Info.plist "$app/Contents/"
clang -arch arm64 -mmacosx-version-min=15.0 -O2 -Wall -Wextra -Werror -fobjc-arc Handoff.m \
  -framework AppKit -o "$app/Contents/MacOS/Focus"
codesign -s - -f "$app"
codesign --verify --strict "$app"
clang -arch x86_64 -arch arm64 -mmacosx-version-min=15.0 -O2 -Wall -Wextra -Werror -fobjc-arc -dynamiclib Focus.m \
  -framework AppKit -framework CoreGraphics -install_name @rpath/NotProtonFocus.dylib -o "$lib"
codesign -s - -f "$lib"
codesign --verify --strict "$lib"
cp notproton-focus.conf "$root/plugins/"
cp README.md LICENSE "$root/"
archive=NotProton-Focus.zip
rm -f "dist/$archive"
(cd build && zip -qrX "../dist/$archive" NotProton-Focus -x '*/.DS_Store')
(cd dist && shasum -a 256 "$archive" > "$archive.sha256")
