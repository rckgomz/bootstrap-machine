#!/usr/bin/env bash
# Import the themes in rex/themes/ that Rex doesn't have yet, then pick this Mac's theme pair
# (dark / light): Rosé Pine / Rosé Pine Dawn, or Apple System Colors / Apple System Colors Light
# for the macOS theme (`mise run theme`). Runs at the end of every `mise bootstrap`
# ([bootstrap.hooks.final]). Safe to repeat, and never fails the bootstrap: anything it can't do
# is printed with the fix.
#
# Without --select it picks the pair only after an import (importing selects the imported theme),
# so a theme picked by hand in Rex sticks. `mise run theme` passes --select.
set -uo pipefail

export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/bin:/bin:$PATH"
REPO="$(cd "$(dirname "$0")/.." && pwd)"
DOMAIN=com.superlogical.rex
. "$REPO/scripts/_theme.sh"

select=false
[ "${1:-}" = "--select" ] && select=true

say() { printf 'rex-themes: %s\n' "$*"; }
# macOS has no `timeout`.
limit() { local s=$1; shift; perl -e 'alarm shift; exec @ARGV or exit 127' "$s" "$@"; }
# ASCII only: the é may be stored as one character or two.
ascii() { LC_ALL=C tr -d '\200-\377' | sed 's/Ros Pine/Rose Pine/'; }
# The themes imported into Rex (JSON stored as binary data in its preferences): "id<TAB>name".
imported() {
  defaults export "$DOMAIN" - 2>/dev/null |
    plutil -extract 'Workspace\.customThemes' raw -o - - 2>/dev/null |
    base64 -D 2>/dev/null | jq -r '.[] | "\(.id // "")\t\(.name)"' 2>/dev/null | ascii
}
# Rex's id for an imported theme name ("custom-<uuid>").
theme_id() {
  local id
  id="$(imported | awk -F'\t' -v n="$(printf '%s' "$1" | ascii)" '$2 == n { print $1; exit }')"
  [ -n "$id" ] || return 1
  case "$id" in custom-*) echo "$id" ;; *) echo "custom-$id" ;; esac
}

[ -d /Applications/Rex.app ] && command -v rex >/dev/null || exit 0

case "$(theme_active)" in
  macos) dark="Apple System Colors"; light="Apple System Colors Light" ;;
  *) dark="Rosé Pine"; light="Rosé Pine Dawn" ;;
esac

have="$(imported | cut -f2)"
missing=()
for file in "$REPO"/rex/themes/*; do
  grep -qxF "$(basename "$file" | ascii)" <<<"$have" || missing+=("$file")
done

if [ ${#missing[@]} -gt 0 ]; then
  pid="$(pgrep -x Rex | head -1)"
  [ -n "$pid" ] || { say "Rex is not running, themes not imported. Open Rex, then run mb again"; exit 0; }
  # The other Mac's app can be connected to this server too: match this Mac's app by process id.
  client="$(limit 10 rex client ls --json 2>/dev/null |
    jq -r --argjson pid "$pid" 'first(.. | objects | select(.info?.kind? == "app" and .principal?.pid? == $pid) | .client_id) // empty')"
  [ -n "$client" ] || { say "Rex is not connected to its server, themes not imported. Reopen Rex, then run mb again"; exit 0; }
  for file in "${missing[@]}"; do
    if limit 15 rex -C "$client" "do" client.theme.import "path=$file" >/dev/null; then
      say "imported $(basename "$file")"
    else
      say "Rex refused the import. Turn on Settings > General > Remote Control (or reopen Rex), then run mb again"
      exit 0
    fi
  done
  select=true
elif ! $select; then
  say "already imported"
  exit 0
fi

dark_id="$(theme_id "$dark")" && light_id="$(theme_id "$light")" || {
  say "couldn't find the ids of $dark / $light: pick them in Rex Settings > Theme"; exit 0; }
if [ "$(defaults read "$DOMAIN" Workspace.darkThemeID 2>/dev/null)" = "$dark_id" ] &&
  [ "$(defaults read "$DOMAIN" Workspace.lightThemeID 2>/dev/null)" = "$light_id" ]; then
  say "$dark / $light already picked"
  exit 0
fi
defaults write "$DOMAIN" Workspace.darkThemeID -string "$dark_id"
defaults write "$DOMAIN" Workspace.lightThemeID -string "$light_id"
say "picked $dark / $light (if Rex still shows the old colors, quit and reopen it)"
exit 0
