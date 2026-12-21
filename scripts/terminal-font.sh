#!/usr/bin/env bash
# Set Terminal.app's default profile font to FiraCode Nerd Font Mono 13 (the same font as Rex and
# Zed). Terminal keeps the font as archived binary data inside "Window Settings", which
# [bootstrap.settings.macos.defaults] can't hold, so this hook does it: export the domain, set the
# profile's Font, import it back only when it changed. Runs on every `mise bootstrap`
# ([bootstrap.hooks.final]). Safe to repeat, and never fails the bootstrap: anything it can't do is
# printed with the fix.
set -uo pipefail

FONT="FiraCodeNFM-Reg" # PostScript name of FiraCode Nerd Font Mono Regular
SIZE=13
DOMAIN=com.apple.Terminal

say() { echo "terminal-font: $*"; }

if [[ "$(uname -s)" != Darwin ]]; then exit 0; fi
if pgrep -x Terminal >/dev/null 2>&1; then
  say "Terminal is open, skipped (it can overwrite the change when it quits). Quit it and run mb again."
  exit 0
fi

tmp="$(mktemp -d)" || exit 0
trap 'rm -rf "$tmp"' EXIT
if ! defaults export "$DOMAIN" "$tmp/terminal.plist" 2>/dev/null; then
  say "couldn't read Terminal's settings, skipped"
  exit 0
fi

# JXA: prints "unchanged", "changed", or "error: ...". Writes the edited plist only when changed.
result="$(osascript -l JavaScript - "$tmp/terminal.plist" "$FONT" "$SIZE" 2>&1 <<'JXA'
ObjC.import('Foundation')
ObjC.import('AppKit')
function run(argv) {
  const [file, name, size] = [argv[0], argv[1], Number(argv[2])]
  const font = $.NSFont.fontWithNameSize(name, size)
  if (font.isNil()) return 'error: font ' + name + ' is not installed'
  const prefs = $.NSMutableDictionary.dictionaryWithContentsOfFile(file)
  if (prefs.isNil()) return 'error: unreadable settings'
  const profileName = prefs.objectForKey('Default Window Settings').isNil()
    ? 'Basic' : ObjC.unwrap(prefs.objectForKey('Default Window Settings'))
  const all = prefs.objectForKey('Window Settings')
  if (all.isNil() || all.objectForKey(profileName).isNil())
    return 'error: no "' + profileName + '" profile yet (open Terminal once, quit it, run mb again)'
  const profile = all.objectForKey(profileName).mutableCopy
  const old = profile.objectForKey('Font')
  if (!old.isNil()) {
    const cur = $.NSKeyedUnarchiver.unarchivedObjectOfClassFromDataError($.NSFont, old, null)
    if (!cur.isNil() && ObjC.unwrap(cur.fontName) === name && cur.pointSize === size) return 'unchanged'
  }
  const data = $.NSKeyedArchiver.archivedDataWithRootObjectRequiringSecureCodingError(font, true, null)
  if (data.isNil()) return 'error: could not archive the font'
  profile.setObjectForKey(data, 'Font')
  const allCopy = all.mutableCopy
  allCopy.setObjectForKey(profile, profileName)
  prefs.setObjectForKey(allCopy, 'Window Settings')
  if (!prefs.writeToFileAtomically(file, true)) return 'error: could not write settings'
  return 'changed ' + profileName
}
JXA
)"

case "$result" in
  unchanged) ;;
  changed*)
    if defaults import "$DOMAIN" "$tmp/terminal.plist" 2>/dev/null; then
      say "set the ${result#changed } profile to FiraCode Nerd Font Mono $SIZE"
    else
      say "couldn't save Terminal's settings, skipped"
    fi
    ;;
  *) say "${result#error: }" ;;
esac
exit 0
