#!/usr/bin/env bash
# Import the Rosé Pine themes from rex/themes/ that Rex doesn't have yet. Runs at the end of every
# `mise bootstrap` ([bootstrap.hooks.final]). Safe to repeat, and never fails the bootstrap:
# anything it can't do is printed with the fix.
set -uo pipefail

export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/bin:/bin:$PATH"
REPO="$(cd "$(dirname "$0")/.." && pwd)"
DOMAIN=com.superlogical.rex

say() { printf 'rex-themes: %s\n' "$*"; }
# macOS has no `timeout`.
limit() { local s=$1; shift; perl -e 'alarm shift; exec @ARGV or exit 127' "$s" "$@"; }
# ASCII only: the é may be stored as one character or two.
ascii() { LC_ALL=C tr -d '\200-\377' | sed 's/^Ros Pine/Rose Pine/'; }
# Names of the themes imported into Rex (JSON stored as binary data in its preferences).
imported() {
  defaults export "$DOMAIN" - 2>/dev/null |
    plutil -extract 'Workspace\.customThemes' raw -o - - 2>/dev/null |
    base64 -D 2>/dev/null | jq -r '.[].name' 2>/dev/null | ascii
}

[ -d /Applications/Rex.app ] && command -v rex >/dev/null || exit 0

# Importing also selects the theme for its mode, so a theme Rex already has is left alone:
# picking another theme by hand sticks.
have="$(imported)"
missing=()
for file in "$REPO"/rex/themes/*; do
  grep -qxF "$(basename "$file" | ascii)" <<<"$have" || missing+=("$file")
done
[ ${#missing[@]} -gt 0 ] || { say "already imported"; exit 0; }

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
exit 0
