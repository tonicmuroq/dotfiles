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
