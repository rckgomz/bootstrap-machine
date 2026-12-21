# macOS theme for zsh-syntax-highlighting, by ANSI number so it follows Rex (macOS / macOS Light).
# Slots: 1 red, 2 green, 3 yellow, 4 blue, 5 purple, 6 teal, 7 label, 8 gray, 9 pink, 11 orange,
# 12 cyan, 13 indigo, 14 mint. Roles follow Xcode's source editor: commands cyan (types and
# project symbols), keywords pink, strings red, escapes and redirection indigo, options purple
# (attributes), comments and separators gray, errors red bold.
# Replaces the Rosé Pine styles set earlier in .zshrc.
ZSH_HIGHLIGHT_STYLES=()
ZSH_HIGHLIGHT_STYLES+=(
  # arguments, paths and options
  default 'fg=7'
  single-hyphen-option 'fg=5'
  double-hyphen-option 'fg=5'
  path 'fg=6,underline'
  path_prefix 'fg=6,underline'
  path_pathseparator 'fg=6,underline'
  path_prefix_pathseparator 'fg=6,underline'
  # commands and keywords
  arg0 'fg=12'
  command 'fg=12'
  builtin 'fg=12'
  function 'fg=12'
  alias 'fg=12'
  suffix-alias 'fg=12'
  global-alias 'fg=12'
  hashed-command 'fg=12'
  precommand 'fg=12,underline'
  autodirectory 'fg=6,underline'
  back-quoted-argument 'fg=12'
  reserved-word 'fg=9'
  # strings and escapes inside them
  single-quoted-argument 'fg=1'
  double-quoted-argument 'fg=1'
  dollar-quoted-argument 'fg=1'
  rc-quote 'fg=1'
  command-substitution-quoted 'fg=1'
  command-substitution-delimiter-quoted 'fg=1'
  back-double-quoted-argument 'fg=13'
  back-dollar-quoted-argument 'fg=13'
  dollar-double-quoted-argument 'fg=14'
  # redirection
  redirection 'fg=13'
  named-fd 'fg=13'
  numeric-fd 'fg=13'
  # separators and delimiters, operators
  commandseparator 'fg=8'
  back-quoted-argument-delimiter 'fg=8'
  command-substitution-delimiter 'fg=8'
  command-substitution-delimiter-unquoted 'fg=8'
  process-substitution-delimiter 'fg=8'
  assign 'fg=11'
  globbing 'fg=11'
  history-expansion 'fg=11'
  # errors and comments
  unknown-token 'fg=1,bold'
  single-quoted-argument-unclosed 'fg=1,bold'
  double-quoted-argument-unclosed 'fg=1,bold'
  dollar-quoted-argument-unclosed 'fg=1,bold'
  back-quoted-argument-unclosed 'fg=1,bold'
  comment 'fg=8'
)
