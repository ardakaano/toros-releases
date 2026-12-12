#!/usr/bin/env bash
# SOURCE OF TRUTH. This file (scripts/install.sh in the private Toros repo) is canonical.
# The copy on ardakaano/toros-releases main must be updated from this file when publishing.
# publish-release.sh reminds you to copy it; it never force-pushes that repo.
#
# Installs the latest Toros release into /Applications.
#
#   curl -fsSL https://raw.githubusercontent.com/ardakaano/toros-releases/main/install.sh | bash
#   curl -fsSL …/install.sh | bash -s -- --version v0.1.4 --dest ~/Applications
#
# What it does: downloads the DMG and its SHA-256, verifies the checksum (mandatory), verifies the
# code signature and the notarization ticket, copies Toros.app into the destination (replacing an
# older one), and opens it. It never uses sudo.
#
# Files fetched with curl are not quarantine-flagged, so even an un-notarized local build opens
# without a Gatekeeper prompt; releases are Developer-ID signed and notarized, so browser
# downloads work too.
#
# Usage: install.sh [-h] [-V TAG] [-d DIR] [-n] [-q]
#   -h, --help            show this help and exit
#   -V, --version TAG     install a specific release (v0.1.4 or 0.1.4)
#   -d, --dest DIR        install somewhere other than /Applications
#   -n, --no-open         do not launch Toros afterwards
#   -q, --quiet           less output
#
# Environment: the same knobs as the flags (TOROS_VERSION, TOROS_DEST, TOROS_NO_OPEN, TOROS_QUIET),
#   plus TOROS_NO_GH=1 to ignore the GitHub CLI, TOROS_REPO=owner/name to install another build,
#   and TOROS_SKIP_SIGNATURE=1 to install a build that is not signed/notarized (local builds only).
set -euo pipefail

REPO="${TOROS_REPO:-ardakaano/toros-releases}"
DEST="${TOROS_DEST:-/Applications}"
QUIET="${TOROS_QUIET:-}"
TAG="${TOROS_VERSION:-}"
OPEN_AFTER=1
[ -n "${TOROS_NO_OPEN:-}" ] && OPEN_AFTER=0

say() { [ -n "$QUIET" ] || printf '%s\n' "$*"; }
die() { printf 'Toros installer: %s\n' "$*" >&2; exit 1; }

while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) awk 'NR == 1 { next } /^#/ { sub(/^# ?/, ""); print; next } { exit }' "$0"; exit 0 ;;
    -V|--version) [ $# -ge 2 ] || die "$1 needs a value"; TAG="$2"; shift 2 ;;
    --version=*) TAG="${1#*=}"; shift ;;
    -d|--dest) [ $# -ge 2 ] || die "$1 needs a value"; DEST="$2"; shift 2 ;;
    --dest=*) DEST="${1#*=}"; shift ;;
    -n|--no-open) OPEN_AFTER=0; shift ;;
    -q|--quiet) QUIET=1; shift ;;
    *) die "unknown option: $1 (try --help)" ;;
  esac
done

[ "$(uname -s)" = Darwin ] || die "Toros is a macOS app."
MACOS_MAJOR="$(sw_vers -productVersion | cut -d. -f1)"
[ "$MACOS_MAJOR" -ge 14 ] || die "Toros needs macOS 14 or newer (this is $(sw_vers -productVersion))."

TMP="$(mktemp -d)"
MNT=""
cleanup() {
  if [ -n "$MNT" ]; then hdiutil detach "$MNT" -quiet 2>/dev/null || true; fi
  rm -rf "$TMP"
}
trap cleanup EXIT INT TERM

# "0.1.4" and "v0.1.4" both work; the release assets are named after the version without the v.
if [ -n "$TAG" ]; then
  TAG="v${TAG#v}"
else
  say "==> Looking up the newest release in $REPO"
  if [ -z "${TOROS_NO_GH:-}" ] && command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    TAG="$(gh release list --repo "$REPO" --limit 1 --json tagName --jq '.[0].tagName')"
  else
    TAG="$(curl -fsSL --retry 3 --retry-delay 2 --proto '=https' --tlsv1.2 \
            "https://api.github.com/repos/$REPO/releases?per_page=1" \
            | grep -m1 '"tag_name"' | sed -E 's/.*"tag_name": *"([^"]+)".*/\1/')"
  fi
  [ -n "$TAG" ] || die "no release found in $REPO"
fi
VER="${TAG#v}"
say "==> Installing $TAG"

DMG="$TMP/Toros-$VER.dmg"
SUMFILE="$TMP/Toros-$VER.dmg.sha256"
if [ -z "${TOROS_NO_GH:-}" ] && command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
  gh release download "$TAG" --repo "$REPO" --pattern 'Toros-*.dmg*' --dir "$TMP"
else
  BASE="https://github.com/$REPO/releases/download/$TAG"
  curl -fsSL --retry 3 --retry-delay 2 --proto '=https' --tlsv1.2 -o "$DMG" "$BASE/Toros-$VER.dmg" \
    || die "could not download Toros-$VER.dmg from $BASE"
  curl -fsSL --retry 3 --retry-delay 2 --proto '=https' --tlsv1.2 -o "$SUMFILE" "$BASE/Toros-$VER.dmg.sha256" \
    || die "could not download Toros-$VER.dmg.sha256 (the checksum is required, not optional)"
fi
[ -f "$DMG" ] || die "the download did not produce Toros-$VER.dmg"

# A checksum we cannot check is a checksum that checks nothing: refuse rather than skip.
[ -f "$SUMFILE" ] || die "checksum file missing; refusing to install an unverified download"
say "==> Verifying the SHA-256 checksum"
EXPECTED="$(awk '{print $1; exit}' "$SUMFILE")"
[ -n "$EXPECTED" ] || die "the checksum file is empty"
ACTUAL="$(shasum -a 256 "$DMG" | awk '{print $1}')"
[ "$ACTUAL" = "$EXPECTED" ] || die "checksum mismatch: expected $EXPECTED, got $ACTUAL"

say "==> Mounting the disk image"
MNT="$(hdiutil attach "$DMG" -nobrowse -readonly | grep -o '/Volumes/.*' | tail -1)"
[ -n "$MNT" ] || die "could not mount the disk image"
[ -d "$MNT/Toros.app" ] || die "Toros.app was not found in the disk image"
APP_SRC="$MNT/Toros.app"

if [ -z "${TOROS_SKIP_SIGNATURE:-}" ]; then
  say "==> Verifying the code signature and the notarization ticket"
  codesign --verify --deep --strict "$APP_SRC" 2>/dev/null \
    || die "the code signature is not valid (set TOROS_SKIP_SIGNATURE=1 only for a build you made yourself)"
  if ! spctl --assess --type execute -vv "$APP_SRC" >/dev/null 2>&1; then
    die "Gatekeeper rejects this build: notarization is missing or invalid (set TOROS_SKIP_SIGNATURE=1 only for a build you made yourself)"
  fi
fi

mkdir -p "$DEST" 2>/dev/null || true
[ -d "$DEST" ] || die "destination does not exist: $DEST"
[ -w "$DEST" ] || die "cannot write to $DEST (choose another directory with --dest)"

if pgrep -f "$DEST/Toros.app/Contents/MacOS/Toros" >/dev/null 2>&1; then
  die "Toros is running; quit it first (⌘Q), then run this again"
fi

say "==> Installing to $DEST"
rm -rf "$DEST/Toros.app"
cp -R "$APP_SRC" "$DEST/Toros.app"
# A curl download carries no quarantine flag; a browser download would, so clear it either way.
xattr -dr com.apple.quarantine "$DEST/Toros.app" 2>/dev/null || true

INSTALLED="$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$DEST/Toros.app/Contents/Info.plist" 2>/dev/null || echo '?')"
say "==> Installed Toros $INSTALLED → $DEST/Toros.app"
if [ -z "$QUIET" ]; then printf '    sha256 %s\n' "$ACTUAL"; fi
if [ "$OPEN_AFTER" = 1 ]; then open "$DEST/Toros.app"; fi
