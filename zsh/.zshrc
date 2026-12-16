# Interactive zsh. No Oh My Zsh: brew plugins + a few vendored OMZ plugins.
# Managed by ~/.config/mise (rckgomz/bootstrap-machine). Machine-only tweaks go in
# $ZDOTDIR/local.zsh (not tracked).

# --- history ---
mkdir -p "$XDG_STATE_HOME/zsh" "$XDG_CACHE_HOME/zsh"
HISTFILE="$XDG_STATE_HOME/zsh/history"
HISTSIZE=50000
SAVEHIST=50000
setopt extended_history hist_ignore_all_dups hist_ignore_space hist_reduce_blanks share_history

# --- options & keys ---
setopt auto_cd auto_pushd pushd_ignore_dups interactive_comments
bindkey -e

# --- completion (brew site-functions + vendored plugins) ---
fpath=("$ZDOTDIR/plugins" /opt/homebrew/share/zsh/site-functions $fpath)
autoload -Uz compinit && compinit -d "$XDG_CACHE_HOME/zsh/zcompdump"
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

# --- mise (tools, env, [shell_alias] aliases) ---
command -v mise >/dev/null && eval "$(mise activate zsh)"

# --- vendored Oh My Zsh plugins ---
for plugin in "$ZDOTDIR"/plugins/*.zsh(N); do source "$plugin"; done
unset plugin

# --- prompt & navigation ---
command -v starship >/dev/null && eval "$(starship init zsh)"
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"
command -v fzf >/dev/null && source <(fzf --zsh)

# --- machine-local overrides ---
[ -f "$ZDOTDIR/local.zsh" ] && source "$ZDOTDIR/local.zsh"

# --- brew plugins (syntax-highlighting must stay last) ---
[ -f /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh ] && source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
[ -f /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ] && source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
