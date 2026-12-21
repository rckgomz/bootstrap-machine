#!/usr/bin/env bash
# Wallpaper for this Mac's theme (`mise run theme`). Runs at the end of every `mise bootstrap`
# ([bootstrap.hooks.final]) and never fails it.
# - Rosé Pine: "leafy" (dynamic, follows light and dark mode) from rose-pine/wallpapers (CC0),
#   pinned to one commit and checked by sha256. From a hook it is set only when first downloaded,
#   so a wallpaper you pick later by hand stays.
# - macOS: the system's own Golden Gate wallpaper; a hook leaves it alone.
# With --set (what `mise run theme` passes) it sets the theme's wallpaper every time.
set -uo pipefail

URL="https://raw.githubusercontent.com/rose-pine/wallpapers/5231136a4c03c027bad61f9a9d775f23feb1e5d9/illustration/leafy-dynamic.heic"
SHA256="76fbbac3ea189e0858fbce14e9423e9f5e1839a173689888521ba82b3589ac7b"
DEST="$HOME/Pictures/Wallpapers/rose-pine-leafy-dynamic.heic"
. "$(cd "$(dirname "$0")" && pwd)/_theme.sh"

say() { printf 'wallpaper: %s\n' "$*"; }
set_picture() {
  if osascript -e "tell application \"System Events\" to tell every desktop to set picture to POSIX file \"$1\"" >/dev/null 2>&1; then
    say "set $(basename "$1") on every display"
  else
    say "set $1 in System Settings > Wallpaper (macOS blocked the change: allow this terminal to control System Events)"
  fi
}

[ "$(uname -s)" = Darwin ] || exit 0
force=false
[ "${1:-}" = "--set" ] && force=true

if [ "$(theme_active)" = macos ]; then
  $force || exit 0
  # The macOS 27 default ships with the system, but not as a file under a known name (27.3 has
  # none in /System/Library/Desktop Pictures; most there are .madesktop). Use one if it shows up.
  pic="$(find "/System/Library/Desktop Pictures" -maxdepth 1 -iname '*golden*' 2>/dev/null | sort | head -1)"
  if [ -n "$pic" ]; then
    set_picture "$pic"
  else
    say "pick Golden Gate in System Settings > Wallpaper (macOS doesn't expose it as a file)"
  fi
  exit 0
fi

if [ -f "$DEST" ]; then
  if $force; then set_picture "$DEST"; else say "already downloaded (pick another in System Settings > Wallpaper if you like)"; fi
  exit 0
fi

mkdir -p "$(dirname "$DEST")"
tmp="$(mktemp "${DEST}.XXXXXX")"
if ! curl -fsSL --max-time 120 -o "$tmp" "$URL"; then
  rm -f "$tmp"; say "download failed, the next mb tries again"; exit 0
fi
if [ "$(shasum -a 256 "$tmp" | cut -d' ' -f1)" != "$SHA256" ]; then
  rm -f "$tmp"; say "checksum mismatch, not used"; exit 0
fi
mv "$tmp" "$DEST"
set_picture "$DEST"
exit 0
