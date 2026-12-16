# cp: cpv, copy with progress via rsync
# Vendored from Oh My Zsh: https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins/cp
# Copyright (c) 2009-2026 Robby Russell and contributors. MIT License:
# https://github.com/ohmyzsh/ohmyzsh/blob/master/LICENSE.txt
# Fetched 2026-12-16 from the master branch.

cpv() {
    rsync -pogbr -hhh --backup-dir="/tmp/rsync-${USERNAME}" -e /dev/null --progress "$@"
}
compdef _files cpv
