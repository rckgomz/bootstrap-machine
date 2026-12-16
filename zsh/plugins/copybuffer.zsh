# copybuffer: Ctrl-O copies the current command line to the clipboard
# Vendored from Oh My Zsh: https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins/copybuffer
# Copyright (c) 2009-2026 Robby Russell and contributors. MIT License:
# https://github.com/ohmyzsh/ohmyzsh/blob/master/LICENSE.txt
# Fetched 2026-12-16 from the master branch.

# clipcopy normally comes from Oh My Zsh's lib/clipboard.zsh; minimal macOS/Linux shim:
(( $+functions[clipcopy] )) || clipcopy() {
  if (( $+commands[pbcopy] )); then pbcopy < "${1:-/dev/stdin}"
  elif (( $+commands[wl-copy] )); then wl-copy < "${1:-/dev/stdin}"
  elif (( $+commands[xclip] )); then xclip -selection clipboard < "${1:-/dev/stdin}"
  fi
}

# copy the active line from the command line buffer
# onto the system clipboard

copybuffer () {
  if builtin which clipcopy &>/dev/null; then
    printf "%s" "$BUFFER" | clipcopy
  else
    zle -M "clipcopy not found. Please make sure you have Oh My Zsh installed correctly."
  fi
}

zle -N copybuffer

bindkey -M emacs "^O" copybuffer
bindkey -M viins "^O" copybuffer
bindkey -M vicmd "^O" copybuffer
