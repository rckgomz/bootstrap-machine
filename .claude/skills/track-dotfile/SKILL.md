---
name: track-dotfile
description: Start (or stop) tracking a dotfile so its history syncs to the private rckgomz/dotfiles origin, declared as a [dotfiles] mode="track" entry in config.toml. Use when asked to track, sync, or back up a config file across Macs.
---

# Track a dotfile

Dotfiles are declared here and their contents live in `rckgomz/dotfiles` (the `mise dot` origin).
Every Mac tracks the same set, and the history watcher service saves and syncs edits.

## 1. Check it is safe to track

- **No secrets.** Refuse files that hold tokens or keys: `~/.config/gh/hosts.yml`, `~/.ssh/*`,
  `~/.npmrc` with auth, `.env`, cloud credentials. Secrets come from 1Password.
- **Never `~/.config/mise`**: this repo syncs it through git.
- Prefer the specific file over a whole directory when the directory holds caches, sessions,
  or machine state. For a directory, add an `exclude` list (see the `~/.config/zsh` entry).
- Machine-only tweaks belong in an excluded file (like `~/.config/zsh/local.zsh`), not in tracking.

## 2. Declare it in config.toml

Add an entry in the Dotfiles section, next to the others:

```toml
[dotfiles."~/.config/<app>/<file>"]
mode = "track"
# exclude = ["cache", ".DS_Store"]   # directories only
```

Do not use `mise dot track` for this: it writes the entry itself, and the declared list in this
repo is the source of truth. Check https://mise.jdx.dev/dotfiles.html if a key looks unfamiliar.

## 3. Validate, ship, apply

```sh
python3 -c 'import tomllib; tomllib.load(open("config.toml","rb")); print("ok")'
```

Open a PR on this repo. After merge, on the Mac that has the file:

```sh
mise bootstrap --only dotfiles --dry-run
mise bootstrap --only dotfiles --yes
mise dot save          # first checkpoint (the watcher saves later edits)
mise dot status        # confirm it is tracked and synced to the origin
```

The other Mac gets the file on its next `mb`. Update the tracked-files list in `README.md`.

## Stop tracking

Remove the entry, then `mise dot untrack <path>` on each Mac (check the current CLI docs first).
The file stays on disk; its history stays in the dotfiles origin.
