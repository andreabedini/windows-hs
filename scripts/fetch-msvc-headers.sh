#!/bin/sh
# Download the headers of the Windows SDK and the MSVC C runtime into msvc/,
# for checking generated struct layouts with clang (see
# check-win32-namespaces.sh). Only Linux x86_64 is supported.
#
# Usage: scripts/fetch-msvc-headers.sh
#
# The files come from Microsoft's Visual Studio installer packages, through
# xwin (https://github.com/Jake-Shadle/xwin), and are licensed under the
# Visual Studio and Windows SDK licence terms, which xwin asks you to accept
# before it downloads anything. Set XWIN_ACCEPT_LICENSE=true to accept them
# without the prompt. Like metadata/, msvc/ is never committed.
#
# The SDK is the one win32metadata is generated from: its
# generation/WinSDK/RecompiledIdlHeaders are those of SDK 10.0.28000
# (sdkddkver.h ends at NTDDI_WIN11_BR). Only the Visual Studio 2026
# manifest (version 18) has that SDK. The manifest lists only recent
# packages, so a pinned version can disappear from it; when moving to a
# new metadata release, change manifest, sdk and crt together.
set -eu

xwin_version=0.10.0
xwin_sha256=d870eb4b2f390878af6da1ccd3cf321d22fcb72720984853b4be732ae597fc88
manifest=18
sdk=10.0.28000
crt=14.52

root=$(cd "$(dirname "$0")/.." && pwd)
dest="$root/msvc"
name="xwin-$xwin_version-x86_64-unknown-linux-musl"
archive="$dest/$name.tar.gz"
url="https://github.com/Jake-Shadle/xwin/releases/download/$xwin_version/$name.tar.gz"

mkdir -p "$dest"

if [ ! -f "$archive" ]; then
  curl --fail --silent --show-error --location --output "$archive.part" "$url"
  mv "$archive.part" "$archive"
fi

actual=$(sha256sum "$archive" | cut -d' ' -f1)
if [ "$actual" != "$xwin_sha256" ]; then
  printf 'error: %s has SHA-256 %s, expected %s\n' "$archive" "$actual" "$xwin_sha256" >&2
  exit 1
fi
tar -xzf "$archive" -C "$dest"

# splat lays the files out as crt/include and sdk/include/{um,shared,...},
# with lower-case links for headers that include each other with the
# wrong case.
rm -rf "$dest/splat"
"$dest/$name/xwin" --cache-dir "$dest/cache" --manifest-version "$manifest" \
  --sdk-version "$sdk" --crt-version "$crt" --arch x86_64 \
  splat --output "$dest/splat"
rm -rf "$dest/cache"
printf '%s\n' "$dest/splat"
