#!/usr/bin/env bash
# Hand packages over from Homebrew to mise: uninstall, via brew, every brew:/brew-cask:
# package that config.macos.toml declares, so `mise bootstrap` reinstalls them as mise-owned.
#
#   scripts/brew-handover.sh            # dry run: list what would be removed (default)
#   scripts/brew-handover.sh --apply    # uninstall them, then `brew autoremove`
#   scripts/brew-handover.sh --apply --force   # run again after a completed handover
#
# Run it BEFORE the first `mise bootstrap` on a machine. mise installs formulae into the
# same Homebrew prefix, so a later run would also remove what mise installed; a marker
# file stops that unless you pass --force.
# Casks: the app is removed and reinstalled by mise. App data in ~/Library is kept (no zap),
# but macOS may ask again for permissions such as Accessibility or Screen Recording.
set -euo pipefail

APPLY=0 FORCE=0
for arg in "$@"; do
  case "$arg" in
    --apply) APPLY=1 ;;
    --force) FORCE=1 ;;
    -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
    *) echo "unknown argument: $arg" >&2; exit 2 ;;
  esac
done

CONFIG="${MISE_CONFIG_DIR:-$HOME/.config/mise}/config.macos.toml"
[ -f "$CONFIG" ] || CONFIG="$(cd "$(dirname "$0")/.." && pwd)/config.macos.toml"
[ -f "$CONFIG" ] || { echo "config.macos.toml not found" >&2; exit 1; }

MARKER="${XDG_STATE_HOME:-$HOME/.local/state}/bootstrap-machine/brew-handover.done"
if [ -f "$MARKER" ] && [ "$FORCE" -eq 0 ]; then
  echo "Handover already done on $(cat "$MARKER"). Nothing to do (use --force to run again)."
  exit 0
fi

BREW="$(command -v brew || true)"
[ -n "$BREW" ] || { [ -x /opt/homebrew/bin/brew ] && BREW=/opt/homebrew/bin/brew; }
if [ -z "$BREW" ]; then
  echo "Homebrew is not installed. Nothing to hand over."
  exit 0
fi

# keys look like: "brew:bat" = ...   "brew-cask:zed" = ...
list_keys() { sed -n -E "s/^[[:space:]]*\"$1:([^\"]+)\".*/\1/p" "$CONFIG"; }
FORMULAE=$(list_keys brew)
CASKS=$(list_keys brew-cask)

INSTALLED_F=$("$BREW" list --formula -1 2>/dev/null || true)
INSTALLED_C=$("$BREW" list --cask -1 2>/dev/null || true)

PREFIX="$("$BREW" --prefix)"
to_f=() to_c=() deps=()
for f in $FORMULAE; do
  grep -qx "${f##*/}" <<<"$INSTALLED_F" || continue
  # Still needed by another installed formula: leave it, it is not ours to remove yet.
  users=$("$BREW" uses --installed "$f" 2>/dev/null | tr '\n' ' ')
  if [ -n "${users// /}" ]; then deps+=("$f (needed by: ${users% })"); else to_f+=("$f"); fi
done
for c in $CASKS; do
  grep -qx "${c##*/}" <<<"$INSTALLED_C" || continue
  # mise-installed casks share the Caskroom but have no Homebrew .metadata: skip them.
  [ -d "$PREFIX/Caskroom/${c##*/}/.metadata" ] && to_c+=("$c")
done

echo "Config: $CONFIG"
echo "Formulae installed by Homebrew and declared in config (${#to_f[@]}): ${to_f[*]:-none}"
echo "Casks installed by Homebrew and declared in config (${#to_c[@]}): ${to_c[*]:-none}"
if [ "${#deps[@]}" -gt 0 ]; then
  echo "Skipped, still a dependency of other Homebrew formulae (mise counts them as installed):"
  printf '  %s\n' "${deps[@]}"
fi

# Not declared in config: left alone, listed so you can decide (brew uninstall by hand)
extra_f=$(grep -vxF -f <(printf '%s\n' $FORMULAE | sed 's#.*/##') <<<"$INSTALLED_F" || true)
extra_c=$(grep -vxF -f <(printf '%s\n' $CASKS | sed 's#.*/##') <<<"$INSTALLED_C" || true)
echo "Left alone, not in config: formulae: $(echo $extra_f) | casks: $(echo $extra_c)"
echo "  (formulae there may be dependencies; 'brew leaves' shows the ones you installed)"

if [ "$APPLY" -eq 0 ]; then
  echo
  echo "Dry run. Re-run with --apply to uninstall these, then run: mise bootstrap"
  exit 0
fi

failed=()
for c in "${to_c[@]}"; do
  echo "==> brew uninstall --cask $c"
  "$BREW" uninstall --cask "$c" || failed+=("cask:$c")
done
for f in "${to_f[@]}"; do
  echo "==> brew uninstall $f"
  # fails (and is skipped) if a formula not managed here still depends on it
  "$BREW" uninstall "$f" || failed+=("$f")
done
"$BREW" autoremove || true

if [ "${#failed[@]}" -gt 0 ]; then
  echo
  echo "Not removed (see errors above): ${failed[*]}"
  echo "Fix and re-run with --apply; the marker is only written after a clean run."
  exit 1
fi

mkdir -p "$(dirname "$MARKER")"
date -u +%Y-%m-%dT%H:%M:%SZ > "$MARKER"
echo
echo "Done. Now run: mise bootstrap"
