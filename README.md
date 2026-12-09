Just dot files
==============

macOS dotfiles. Each tool has its own directory, and a Makefile target symlinks it into place, so edits made through the symlink land in this repo.

## Setup

```sh
brew install neovim tree-sitter-cli node tmux antidote direnv autojump fzf jq gh git-lfs
brew install --cask kitty iterm2 font-jetbrains-mono-nerd-font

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
| `zshrc/` | `zsh` | `~/.zshrc`, `~/.config/zsh/zsh_plugins.txt` |
| `agents/` | `agents` | `~/.claude/statusline-command.sh` |
| `git/` | `git` | `~/.gitconfig`, `~/.gitignore` |
| `kitty/` | `kitty` | `~/.config/kitty` |
| `ssh/` | `ssh` | `~/.ssh/config`, `~/.ssh/allowed_signers` |
| `iterm2/` | `iterm2` | iTerm2 dynamic profile `tonic.json`, plus `defaults write` prefs |
| `rime/` | `rime`, `rime-sync` | `~/Library/Rime` (Squirrel on rime-ice) |
| `launchd/` | `gcloud-auth-sync` | `~/Library/LaunchAgents/local.gcloud-auth-sync.plist` (MacBook Pro only) |

Not wired into the Makefile:

- `agents/codex/`: Codex hook that feeds Claude Code memory to Codex; `~/.codex/hooks` is a hand-made symlink to this directory.
- `surge/tailscale.sgmodule`: import it in Surge.
- `assets/*.icc`: display color profile.
- `iterm2/tonyseek.json`, `kitty/kitty.app.icns.bak`: old profile and icon, kept for reference.

Machine-local settings stay out of the repo: `~/.extra.zsh` is sourced by the zshrc, `~/.gitconfig.local` is included by the gitconfig.

## Neovim

A single `nvim/init.lua`, plugins managed by lazy.nvim (bootstrapped on first start). Needs Neovim 0.11+.

- Options: 4-space indent by default, tabs for Go/Make/gitconfig, 2 spaces for web, Lua, YAML, C/C++ and Java. Mouse off, system clipboard, no swap/backup files, no auto comment leader on new lines.
- LSP: mason installs and `vim.lsp.config` sets up lua_ls, bashls, clangd, cssls, gopls, html, jsonls, pyright, rust_analyzer (clippy), taplo, yamlls and ts_ls. Projects on TypeScript 7 get its native `tsc --lsp` instead of ts_ls. LSP semantic highlighting is turned off.
- Format on save via conform: goimports + gofumpt for Go, ruff for Python, prettier(d) for JS/TS, LSP for the rest.
- Completion: nvim-cmp (LSP, path, buffer). Debugging: nvim-dap + dap-ui for Go (delve) and Python.
- UI: kanagawa theme, lualine, bufferline, nvim-tree, outline, dashboard, gitsigns, which-key, render-markdown. Treesitter (`main` branch) installs a parser the first time a filetype opens.

Keys (`<leader>` is `\`):

| Key | Action |
|---|---|
| `jk` | Leave insert mode |
| `<C-h/j/k/l>` | Move between windows |
| `<leader>f` / `g` / `o` / `bb` | Find files / live grep / recent files / buffers |
| `<leader>rg` | Grep word under cursor |
| `<leader>xx` / `xb` | Diagnostics, all / current buffer |
| `gd` `gt` `gr` `gi` | Definition, type definition, references, implementations |
| `K` / `<leader>rn` / `<leader>ca` | Hover / rename / code action |
| `<leader>w` | Format buffer |
| `<leader>e` / `<leader>l` | File tree / symbol outline |
| `<S-h>` / `<S-l>` | Previous / next buffer |
| `<leader>d…` | Debugger (`db` breakpoint, `dc` continue, `du` UI, …) |

## kitty

`kitty/kitty.conf`, colors in `kitty/current-theme.conf` (One Dark). JetBrainsMono Nerd Font 14, block cursor, splits + stack layouts, inactive splits dimmed, tab bar on top from two tabs, 10M lines of scrollback, copy on select. Remote control listens on `unix:/tmp/kitty`.

| Key | Action |
|---|---|
| `cmd+d` / `cmd+shift+d` | Split side by side / top and bottom, in the current dir |
| `cmd+[` / `cmd+]` | Previous / next split |
| `cmd+shift+enter` | Zoom the current split (stack layout) |
| `cmd+t` / `cmd+shift+t` | New tab in the current dir / in home |
| `cmd+1`…`cmd+9` | Go to tab |
| `cmd+w` | Close split, asks if a program is running |
| `cmd+f` / `cmd+shift+f` | fzf over scrollback / open scrollback in pager |
| `cmd+p` | Pick a `file:line` on screen and open it |
| `cmd+k` / `cmd+r` | Clear screen and scrollback / clear screen |
| `cmd+enter` | Toggle fullscreen |
| `cmd+,` | Edit `kitty.conf` in a new tab |

## tmux

`tmux/tmux.conf` plus the Kanagawa status bar in `tmux/kanagawa.conf`. True color, mouse on, vi copy mode, 64k lines of history, `prefix h/j/k/l` to move between panes. The status bar shows each window's index and working directory, nothing else.

## zsh

`zshrc/antidote` is the `.zshrc`. Plugins come from `zshrc/zsh_plugins.txt` through antidote: the oh-my-zsh library with its autojump, brew, fzf, git and golang plugins, zsh-completions, zsh-syntax-highlighting, and the spaceship prompt (user, dir, host, git, package, Go, venv). It also sets up Homebrew, `GOPATH=~/.go`, Cargo, `~/.local/bin` and direnv, and sources `~/.extra.zsh`.

## git and ssh

- Commits and tags are SSH-signed with `~/.ssh/id_ed25519.pub`; `ssh/allowed_signers` lets `git log --show-signature` verify them.
- GitHub HTTPS credentials come from `gh auth git-credential`. Git LFS is on. Push defaults to the current branch. Editor is nvim.
- `git/gitignore` is the global ignore file (Python caches, venvs, `.env`, `.envrc`, `.claude`, …).
- `ssh/config` reaches GitHub SSH over port 443 and keeps connections alive with keys added to the agent.

## iTerm2

`iterm2/tonic.json` is a dynamic profile (JetBrainsMono Nerd Font 14). `make iterm2` links it, makes it the default profile, and writes a few UI prefs with `defaults write` (tab bar, pane titles, split dimming, quit when the last window closes).

## Agents

- `agents/statusline-command.sh`: Claude Code status line in Kanagawa colors: dir, git branch (`*` when dirty), model, context used and left, and 5-hour / 7-day quota left. It turns orange at 35% left and pink at 15%. Needs `jq`, and `statusLine.command` in `~/.claude/settings.json` set to `~/.claude/statusline-command.sh`.
- `agents/codex/claude_memory.py`: a Codex `SessionStart` / `SubagentStart` hook. It finds the Claude Code `MEMORY.md` of the current project (walking up from the cwd and the git worktree's main checkout) and hands its first 16 KiB to Codex as read-only context. Registered by hand in `~/.codex/hooks.json`.

## launchd

`make gcloud-auth-sync` (MacBook Pro only) installs a LaunchAgent that runs `launchd/gcloud-auth-sync` whenever `~/.config/gcloud/credentials.db` changes and every 10 minutes. The script rsyncs the gcloud credentials to `macmini.local` over SSH, so a `gcloud auth login` on the laptop also logs in the Mac mini.

## Surge

`surge/tailscale.sgmodule` keeps private ranges out of Surge's TUN and sends Tailscale's `100.64.0.0/10` direct, so Surge and Tailscale can run together.

## Rime (Squirrel)

- `make rime` clones [rime-ice](https://github.com/iDvel/rime-ice) into `rime/rime-ice/` (gitignored), symlinks its files and the `rime/*.custom.yaml` patches into `~/Library/Rime`, points the Rime sync dir at `rime/sync/`, and redeploys Squirrel.
- The patches: rime-ice as the only schema, 8 candidates per page, Shift does not switch to English, ASCII punctuation in Chinese mode (`{` `}` give 「」), first-letter and `zh/ch/sh` abbreviations, `Shift+BackSpace` deletes a learned candidate, `-` pages up only after `=` has paged down, otherwise it stays in the input (`free-tier` + Return types `free-tier`), and a macOS-style light/dark candidate panel.
- Pinned candidates go in `rime/my_phrase.txt` (`词<Tab>编码<Tab>权重`), not in rime-ice's `custom_phrase.txt`; they rank above rime-ice's own pinned phrases. Redeploy Squirrel after editing.
- To update rime-ice: `git -C rime/rime-ice pull && make rime`.
- User dictionary sync: `make rime-sync` merges every `rime/sync/*/rime_ice.userdb.txt` into the local dictionary, then exports the local one to `rime/sync/<installation_id>/`. Commit that file. Each machine has its own `installation_id` (in `~/Library/Rime/installation.yaml`), so machines never overwrite each other; the merge keeps the higher count of every word.
