#!/usr/bin/env bash
# Make NX2Apple-macOS-arm64.dmg on this Mac: NX2Apple.app plus an Applications symlink, drag to install.
#
#   tools/make_dmg.sh                 build the app from this checkout (tools/try-local), then package it
#   tools/make_dmg.sh NX2Apple.app    package an app that is already built
#   tools/make_dmg.sh NX2Apple.app out.dmg
#
# The default output is NX2Apple-macOS-arm64.dmg in the current folder. The app is ad-hoc signed, like
# the release zip, so the first launch after installing is right-click, Open. CI makes the same DMG in
# the Package step of .github/workflows/build-mac-app.yml and uploads it beside the zip.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
app=${1:-}
out=${2:-$PWD/NX2Apple-macOS-arm64.dmg}
case "$out" in /*) ;; *) out=$PWD/$out ;; esac

die() { echo "make_dmg: $*" >&2; exit 1; }
command -v hdiutil > /dev/null || die "needs hdiutil: run it on a Mac"

work=""
cleanup() { [ -z "$work" ] || rm -rf "$work"; }
trap cleanup EXIT

if [ -z "$app" ]; then
    [ "$(uname -s)" = Darwin ] && [ "$(uname -m)" = arm64 ] || die "building the app needs an Apple silicon Mac"
    work=$(mktemp -d "${TMPDIR:-/tmp}/nx2apple-dmg.XXXXXX")
    "$ROOT/tools/try-local" --no-open --dir "$work/build"
    app="$work/build/NX2Apple.app"
fi
[ -d "$app" ] || die "no app bundle at $app"
app=$(cd "$(dirname "$app")" && pwd)/$(basename "$app")

staging=$(mktemp -d "${TMPDIR:-/tmp}/nx2apple-dmg-staging.XXXXXX")
work=${work:-$staging}
# ditto, not cp: it keeps the bundle's signature, extended attributes and symlinks as they are.
ditto "$app" "$staging/NX2Apple.app"
ln -s /Applications "$staging/Applications"
rm -f "$out"
hdiutil create -volname NX2Apple -srcfolder "$staging" -ov -format UDZO "$out"
hdiutil verify "$out"
rm -rf "$staging"
[ "$work" = "$staging" ] && work=""
echo "make_dmg: $out"
shasum -a 256 "$out"
echo "make_dmg: open it, drag NX2Apple to Applications, then right-click NX2Apple and choose Open the first time"
