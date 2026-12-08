# Notes for agents

See `README.md` for what each directory is. This file is how to change things.

## Adding or changing a config

- One directory per tool. The real file lives in the repo; the Makefile target symlinks it into place. Never copy a config into `$HOME`.
- Directories: `ln -sfn $(CURDIR)/<dir> <dest>`. Files: `ln -sf $(CURDIR)/<file> <dest>`. `mkdir -p` the parent first when it may not exist.
- Add every target to `.PHONY`. Add it to `all` only if it works on any machine with nothing extra installed: `rime` (needs Squirrel) and `gcloud-auth-sync` (MacBook Pro only) are left out on purpose.
- `ln -sfn` will not replace a real directory. If the destination is a real directory, move it aside by hand once; don't put `rm -rf` in the Makefile.
- Files that need absolute paths (launchd plists) are rendered with `sed` from `@HOME@` / `@DOTFILES@` placeholders instead of symlinked.
- Generated, third-party and state files go in `.gitignore`, not in git: `nvim/lazy-lock.json`, `rime/rime-ice/`, everything under `rime/sync/` except `*.userdb.txt`.
- Secrets and per-machine values go in `~/.extra.zsh` or `~/.gitconfig.local`, never in the repo.
- When you add, remove or rename something, update `README.md` too.

## Neovim

- Everything is in `nvim/init.lua`; keep it one file. A plugin is one spec in the `require("lazy").setup({...})` list, with its keymaps in that spec (`keys` or its `config`). Editor-wide options, keymaps and autocmds stay at the top.
- LSP uses the Neovim 0.11 API, not `require("lspconfig").<x>.setup()`. To add a server, add its lspconfig name to the `servers` table in the `mason-lspconfig.nvim` spec; mason installs and enables it, and the loop passes it to `vim.lsp.config` with the cmp capabilities.
- `ts_ls` and `tsc` share one rule: a project whose `node_modules/typescript` is 7+ gets `tsc --lsp`, every other gets `ts_ls`. Keep both `root_dir`s going through `uses_native_tsc`.
- `LspAttach` clears `semanticTokensProvider` on purpose; colors come from treesitter only.
- To add a formatter, add it to conform's `formatters_by_ft` and its mason name to mason-tool-installer's `ensure_installed`.
- Per-filetype indent is in the two `FileType` autocmds near the top.
- `nvim/lazy-lock.json` is gitignored, so plugins are not pinned.
- Check: `nvim --headless +qa` prints startup errors (it exits 0 even then, so read the output). Inside nvim: `:Lazy`, `:Mason`, `:checkhealth`.

## kitty

- Edit `kitty/kitty.conf`. A running kitty reloads it with `ctrl+cmd+,` (`cmd+,` is remapped to open the file).
- `kitty/current-theme.conf` is One Dark with hand edits (green active border, tab bar and titlebar colors). `kitten themes` would overwrite it and the `BEGIN_KITTY_THEME` block, so edit colors in `current-theme.conf` by hand.
- `cmd+d` / `cmd+shift+d` switch to the `splits` layout before splitting, because `cmd+shift+enter` may have left the tab in `stack`. Keep that `goto_layout splits` step in any new split mapping.
- Remote control is on. kitty adds its pid to the socket (`/tmp/kitty-<pid>`); inside a kitty window `kitten @ ...` finds it through `$KITTY_LISTEN_ON`.

## tmux

- Behavior goes in `tmux/tmux.conf`, colors and the status bar in `tmux/kanagawa.conf`.
- `tmux.conf` sources `~/.config/tmux/kanagawa.conf` by absolute path, so it only works through the `make tmux` symlink.
- The window list shortens the pane path with a hardcoded `/Users/tonic` → `~`.
- Reload: `tmux source-file ~/.config/tmux/tmux.conf`.

## zsh

- `zshrc/antidote` is the `.zshrc`. Plugins go in `zshrc/zsh_plugins.txt`; `zsh-users/zsh-syntax-highlighting` must stay last.
- The plugin bundle is cached at `~/.cache/zsh/zsh_plugins.zsh` and rebuilt when `zsh_plugins.txt` is newer. Clones live in `~/.local/share/antidote`.
- `compdef` is a stub while plugins load; the calls are replayed after `compinit`. Keep `compinit` after the bundle is sourced.
- `~/.extra.zsh` is sourced before the PATH exports, so Homebrew and `~/.local/bin` end up ahead of anything it prepends.
- Check: `zsh -i -c exit` prints startup errors.

## git and ssh

- The signing key is `~/.ssh/id_ed25519.pub`. If it changes, update `ssh/allowed_signers` too, or signatures stop verifying.
- `git/gitignore` applies to every repo on the machine; only put junk files there.
- Per-machine git settings go in `~/.gitconfig.local`.

## iTerm2

- Edit `iterm2/tonic.json` directly, not through iTerm2's Settings.
- Its `Guid` is also the `Default Bookmark Guid` in the Makefile; change both together. `iterm2/tonyseek.json` has the same GUID, so never link it next to `tonic.json`.
- App-wide prefs are `defaults write com.googlecode.iterm2 ...` lines in the `iterm2` target. To find a key, diff `defaults read com.googlecode.iterm2` before and after changing it in the UI.

## Agents

- `agents/statusline-command.sh` runs on every Claude Code status refresh: POSIX `sh`, one `jq` call, cheap `git` calls only. Colors are Kanagawa true-color escapes. Test it with a sample payload:
  ```sh
  echo '{"workspace":{"current_dir":"'"$PWD"'"},"model":{"display_name":"Opus"},"context_window":{"remaining_percentage":30}}' | agents/statusline-command.sh
  ```
- `make agents` only links the script; `~/.claude/settings.json` is not in this repo.
- `agents/codex/claude_memory.py` is a Codex hook, stdlib Python only. It must never fail the hook: print `{}` when there is nothing to add, errors go to stderr. It only reads Claude memory, never writes it. The project dir name follows Claude Code's: every character outside `[a-zA-Z0-9_-]` becomes `-`.
- `~/.codex/hooks.json`, which registers the hook, is hand-written and not in this repo.

## launchd

- `launchd/local.gcloud-auth-sync.plist` is rendered, not linked: after editing it, run `make gcloud-auth-sync` again (it boots the old job out first). The plist runs `launchd/gcloud-auth-sync` from the repo, so edits to the script apply on the next run.
- The rsync uses SSH `BatchMode`; `macmini.local` must take the key without a prompt.
- Check: `launchctl print gui/$(id -u)/local.gcloud-auth-sync` shows the last exit code. No log file is set.

## Rime (Squirrel)

- Only edit `rime/*.custom.yaml`. They are Rime `patch:` files over rime-ice (`rime_ice.custom.yaml`, `default.custom.yaml`) and over Squirrel's built-in `squirrel.yaml` (`squirrel.custom.yaml`). Don't edit files in `rime/rime-ice/`; `git pull` there would overwrite them.
- Apply a change with `"/Library/Input Methods/Squirrel.app/Contents/MacOS/Squirrel" --reload` (or `make rime`). Check the merged result in `~/Library/Rime/build/*.yaml` and errors in `$TMPDIR/rime.squirrel/rime.squirrel.WARNING`.
- Squirrel colors are `0xBBGGRR` / `0xAABBGGRR`, not RGB.
- Don't commit the live user dictionary (`~/Library/Rime/rime_ice.userdb/`, LevelDB). Run `make rime-sync` and commit the exported `rime/sync/<id>/rime_ice.userdb.txt`.

## Tests

- `agents/codex/`: `cd agents/codex && python3 -m unittest test_claude_memory`.

## Commits

- Commit straight to `main`; commits are SSH-signed by the gitconfig.
- Short imperative subject saying what changed, e.g. `Add tmux configuration with Kanagawa status bar`.
- Docs in English.
