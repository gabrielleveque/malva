#!/usr/bin/env bash
# Downloads the pinned libghostty build (GhosttyKit.xcframework) and the
# resources it needs at run time (themes, shell integration, terminfo).
#
# The build comes from the releases of macterm/ghostty, a fork of Ghostty that
# publishes a prebuilt xcframework. Change GHOSTTY_TAG to move to another build.
set -euo pipefail

GHOSTTY_REPO="macterm/ghostty"
GHOSTTY_TAG="build-2026-12-01-7f14c14"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
STAMP="$ROOT/.ghostty-tag"
RESOURCES="$ROOT/Malva/Resources"
BASE_URL="https://github.com/$GHOSTTY_REPO/releases/download/$GHOSTTY_TAG"

if [[ -f "$STAMP" && "$(cat "$STAMP")" == "$GHOSTTY_TAG" \
  && -d "$ROOT/GhosttyKit.xcframework" && -d "$RESOURCES/ghostty" && -d "$RESOURCES/terminfo" ]]; then
  echo "libghostty $GHOSTTY_TAG is already installed"
  exit 0
fi

STAGING="$(mktemp -d)"
trap 'rm -rf "$STAGING"' EXIT

echo "Downloading libghostty $GHOSTTY_TAG"
curl -fsSL "$BASE_URL/GhosttyKit.xcframework.tar.gz" -o "$STAGING/kit.tar.gz"
curl -fsSL "$BASE_URL/ghostty-resources.tar.gz" -o "$STAGING/resources.tar.gz"

rm -rf "$ROOT/GhosttyKit.xcframework" "$RESOURCES/ghostty" "$RESOURCES/terminfo"
mkdir -p "$RESOURCES"
tar xzf "$STAGING/kit.tar.gz" -C "$ROOT"
tar xzf "$STAGING/resources.tar.gz" -C "$RESOURCES"

echo "$GHOSTTY_TAG" > "$STAMP"
echo "Installed libghostty $GHOSTTY_TAG"
