# CLI wrappers that get their token from fnox (1Password vault "Dev") for that one command.
# Sourced from ~/.config/zsh/.zshenv (a tracked dotfile), so every zsh has them: your terminal and the non-interactive shells
# Claude Code runs. Keep this file to function definitions: it runs at every shell start.
#
# fnox's daemon caches values in memory (see fnox/config.toml), so 1Password asks for Touch ID
# only now and then, not on every call. Before fnox is installed or 1Password is signed in
# (a fresh Mac), the command runs without a token instead of failing.

_fnox_wrap() {
  local cmd=$1; shift
  local bin=${commands[$cmd]}
  if [[ -z $bin ]]; then
    echo "$cmd: not installed" >&2
    return 127
  fi
  if (( $+commands[fnox] )); then
    fnox exec -- "$bin" "$@"
  else
    "$bin" "$@"
  fi
}

gh() { _fnox_wrap gh "$@"; }
