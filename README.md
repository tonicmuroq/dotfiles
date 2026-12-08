Just dot files
==============

macOS dotfiles. Each tool has its own directory, and a Makefile target symlinks it into place, so edits made through the symlink land in this repo.

## Setup

```sh
git clone <this repo> ~/.dotfiles
cd ~/.dotfiles
make          # nvim tmux zsh agents git kitty ssh iterm2
make rime     # Squirrel input method, after `brew install --cask squirrel-app`
```

Every target can be run on its own, e.g. `make kitty`.

## What's here

| Directory | Target | Goes to |
|---|---|---|
| `nvim/` | `nvim` | `~/.config/nvim` |
| `tmux/` | `tmux` | `~/.config/tmux` |
| `zshrc/` | `zsh` | `~/.zshrc`, `~/.config/zsh/zsh_plugins.txt` (antidote + oh-my-zsh + spaceship) |
| `agents/` | `agents` | `~/.claude/statusline-command.sh` (Claude Code status line) |
| `git/` | `git` | `~/.gitconfig`, `~/.gitignore` |
| `kitty/` | `kitty` | `~/.config/kitty` |
| `ssh/` | `ssh` | `~/.ssh/config`, `~/.ssh/allowed_signers` |
| `iterm2/` | `iterm2` | iTerm2 dynamic profile `tonic.json`, plus `defaults write` prefs |
| `rime/` | `rime`, `rime-sync` | `~/Library/Rime` (Squirrel on rime-ice) |
| `launchd/` | `gcloud-auth-sync` | LaunchAgent that pushes gcloud login to `macmini.local` (MacBook Pro only) |

Not wired into the Makefile:

- `agents/codex/`: Codex hook that feeds Claude Code memory to Codex; `~/.codex/hooks` is a hand-made symlink to this directory.
- `surge/tailscale.sgmodule`: import it in Surge.
- `assets/*.icc`: display color profile.
- `iterm2/tonyseek.json`, `kitty/kitty.app.icns.bak`.

Machine-local settings stay out of the repo: `~/.extra.zsh` is sourced by the zshrc, `~/.gitconfig.local` is included by the gitconfig.

## Rime (Squirrel)

- `make rime` clones [rime-ice](https://github.com/iDvel/rime-ice) into `rime/rime-ice/` (gitignored), symlinks its files and the `rime/*.custom.yaml` patches into `~/Library/Rime`, points the Rime sync dir at `rime/sync/`, and redeploys Squirrel.
- To update rime-ice: `git -C rime/rime-ice pull && make rime`.
- User dictionary sync: `make rime-sync` merges every `rime/sync/*/rime_ice.userdb.txt` into the local dictionary, then exports the local one to `rime/sync/<installation_id>/`. Commit that file. Each machine has its own `installation_id` (in `~/Library/Rime/installation.yaml`), so machines never overwrite each other; the merge keeps the higher count of every word.
