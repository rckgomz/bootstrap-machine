#!/usr/bin/env bash
# Rosé Pine wallpaper ("leafy", dynamic: it follows light and dark mode) from rose-pine/wallpapers
# (CC0), pinned to one commit and checked by sha256. Runs at the end of every `mise bootstrap`
# ([bootstrap.hooks.final]). It sets the wallpaper only when it first downloads the file, so a
# wallpaper you pick later by hand stays. Never fails the bootstrap.
set -uo pipefail

URL="https://raw.githubusercontent.com/rose-pine/wallpapers/5231136a4c03c027bad61f9a9d775f23feb1e5d9/illustration/leafy-dynamic.heic"
SHA256="76fbbac3ea189e0858fbce14e9423e9f5e1839a173689888521ba82b3589ac7b"
DEST="$HOME/Pictures/Wallpapers/rose-pine-leafy-dynamic.heic"

say() { printf 'wallpaper: %s\n' "$*"; }

[ "$(uname -s)" = Darwin ] || exit 0
if [ -f "$DEST" ]; then
  say "already downloaded (pick another in System Settings > Wallpaper if you like)"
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

if osascript -e "tell application \"System Events\" to tell every desktop to set picture to POSIX file \"$DEST\"" >/dev/null 2>&1; then
  say "set on every display"
else
  say "downloaded to $DEST; set it in System Settings > Wallpaper (macOS blocked the change: allow this terminal to control System Events)"
fi
exit 0
