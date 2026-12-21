# Sourced by scripts/*.sh and tasks/theme (not executable on its own).
# This Mac's theme: "macos" when the theme-macos config environment is selected (MISE_ENV, or
# env in ~/.config/mise/miserc.local.toml, which `mise run theme` writes), else "rose-pine".
theme_active() {
  local envs="${MISE_ENV:-}"
  local rc="${MISE_CONFIG_DIR:-$HOME/.config/mise}/miserc.local.toml"
  if [ -z "$envs" ] && [ -f "$rc" ]; then
    envs="$(sed -n 's/^[[:space:]]*env[[:space:]]*=[[:space:]]*\[\(.*\)\].*/\1/p' "$rc" | tr -d '"'"'"' ')"
  fi
  case ",$envs," in
    *,theme-macos,*) echo macos ;;
    *) echo rose-pine ;;
  esac
}
