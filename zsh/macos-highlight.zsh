# macOS theme for zsh-syntax-highlighting: Apple's system colors by ANSI number, so it follows Rex
# (macOS System Dark / Light). Roles as in config.theme-macos.toml: commands blue, keywords purple,
# strings green, options and assignments yellow, redirection teal, comments gray, errors red.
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
  arg0 'fg=4'
  command 'fg=4'
  builtin 'fg=4'
  function 'fg=4'
  alias 'fg=4'
  suffix-alias 'fg=4'
  global-alias 'fg=4'
  hashed-command 'fg=4'
  precommand 'fg=4,underline'
  autodirectory 'fg=7,underline'
  back-quoted-argument 'fg=4'
  reserved-word 'fg=5'
  # strings and escapes inside them
  single-quoted-argument 'fg=2'
  double-quoted-argument 'fg=2'
  dollar-quoted-argument 'fg=2'
  rc-quote 'fg=2'
  command-substitution-quoted 'fg=2'
  command-substitution-delimiter-quoted 'fg=2'
  back-double-quoted-argument 'fg=6'
  back-dollar-quoted-argument 'fg=6'
  dollar-double-quoted-argument 'fg=6'
  # redirection
  redirection 'fg=6'
  named-fd 'fg=6'
  numeric-fd 'fg=6'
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
