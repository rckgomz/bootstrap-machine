# Sourced from ~/.zshenv (which sets ZDOTDIR) for every zsh: keep it to env vars.
# Managed by ~/.config/mise (rckgomz/bootstrap-machine). Do not edit the symlink target in place.
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export STARSHIP_CONFIG="$XDG_CONFIG_HOME/starship/starship.toml"
typeset -U path
path=("$HOME/.local/bin" $path)
