# macOS theme for zsh-syntax-highlighting, by ANSI number so it follows Rex (macOS Classic Dark /
# Light, from huacnlee/zed-theme-macos-classic). Slots follow that theme's syntax roles, in both
# modes: 1 red (errors), 2 strings, 3 attributes, 4 keywords, 5 types, 6 functions, 7 text,
# 8 comments. Commands use the function color, keywords the keyword color, strings green.
# Replaces the Rosé Pine styles set earlier in .zshrc.
ZSH_HIGHLIGHT_STYLES=()
ZSH_HIGHLIGHT_STYLES+=(
  # arguments, paths and options
  default 'fg=7'
  single-hyphen-option 'fg=3'
  double-hyphen-option 'fg=3'
  path 'fg=7,underline'
  path_prefix 'fg=7,underline'
  path_pathseparator 'fg=7,underline'
  path_prefix_pathseparator 'fg=7,underline'
  # commands (functions) and keywords
  arg0 'fg=6'
  command 'fg=6'
  builtin 'fg=6'
  function 'fg=6'
  alias 'fg=6'
  suffix-alias 'fg=6'
  global-alias 'fg=6'
  hashed-command 'fg=6'
  precommand 'fg=6,underline'
  autodirectory 'fg=7,underline'
  back-quoted-argument 'fg=6'
  reserved-word 'fg=4'
  # strings and escapes inside them
  single-quoted-argument 'fg=2'
  double-quoted-argument 'fg=2'
  dollar-quoted-argument 'fg=2'
  rc-quote 'fg=2'
  command-substitution-quoted 'fg=2'
  command-substitution-delimiter-quoted 'fg=2'
  back-double-quoted-argument 'fg=5'
  back-dollar-quoted-argument 'fg=5'
  dollar-double-quoted-argument 'fg=5'
  # redirection
  redirection 'fg=5'
  named-fd 'fg=5'
  numeric-fd 'fg=5'
  # separators and delimiters, operators
  commandseparator 'fg=8'
  back-quoted-argument-delimiter 'fg=8'
  command-substitution-delimiter 'fg=8'
  command-substitution-delimiter-unquoted 'fg=8'
  process-substitution-delimiter 'fg=8'
  assign 'fg=3'
  globbing 'fg=3'
  history-expansion 'fg=3'
  # errors and comments
  unknown-token 'fg=1,bold'
  single-quoted-argument-unclosed 'fg=1,bold'
  double-quoted-argument-unclosed 'fg=1,bold'
  dollar-quoted-argument-unclosed 'fg=1,bold'
  back-quoted-argument-unclosed 'fg=1,bold'
  comment 'fg=8'
)
