.PHONY: all nvim tmux zsh agents git kitty ssh iterm2 rime rime-sync gcloud-auth-sync

SQUIRREL := /Library/Input Methods/Squirrel.app/Contents/MacOS/Squirrel
RIME_ICE := $(CURDIR)/rime/rime-ice

all: nvim tmux zsh agents git kitty ssh iterm2

nvim:
	ln -sfn $(CURDIR)/nvim ~/.config/nvim

tmux:
	mkdir -p ~/.config
	ln -sfn $(CURDIR)/tmux ~/.config/tmux

zsh:
	ln -sf $(CURDIR)/zshrc/antidote ~/.zshrc
	mkdir -p ~/.config/zsh
	ln -sf $(CURDIR)/zshrc/zsh_plugins.txt ~/.config/zsh/zsh_plugins.txt

agents:
	ln -sf $(CURDIR)/agents/statusline-command.sh ~/.claude/statusline-command.sh

git:
	ln -sf $(CURDIR)/git/gitconfig ~/.gitconfig
	ln -sf $(CURDIR)/git/gitignore ~/.gitignore

kitty:
	ln -sfn $(CURDIR)/kitty ~/.config/kitty

ssh:
	mkdir -p ~/.ssh
	ln -sf $(CURDIR)/ssh/config ~/.ssh/config
	ln -sf $(CURDIR)/ssh/allowed_signers ~/.ssh/allowed_signers

iterm2:
	mkdir -p ~/Library/Application\ Support/iTerm2/DynamicProfiles
	ln -sf $(CURDIR)/iterm2/tonic.json ~/Library/Application\ Support/iTerm2/DynamicProfiles/tonic.json
	defaults write com.googlecode.iterm2 HideTab -bool false
	defaults write com.googlecode.iterm2 QuitWhenAllWindowsClosed -bool true
	defaults write com.googlecode.iterm2 ShowFullScreenTabBar -bool false
	defaults write com.googlecode.iterm2 ShowPaneTitles -bool false
	defaults write com.googlecode.iterm2 SplitPaneDimmingAmount -float 0.2
	defaults write com.googlecode.iterm2 TabStyleWithAutomaticOption -int 5
	defaults write com.googlecode.iterm2 WindowNumber -bool false
	defaults write com.googlecode.iterm2 "Default Bookmark Guid" -string "A2EA77C9-57BB-4497-B6C2-DC1E7B761E70"

rime:
	test -d $(RIME_ICE) || git clone --depth 1 https://github.com/iDvel/rime-ice.git $(RIME_ICE)
	mkdir -p ~/Library/Rime
	cd $(RIME_ICE) && for f in cn_dicts en_dicts lua opencc custom_phrase.txt $$(ls *.yaml | grep -vx -e squirrel.yaml -e weasel.yaml); do ln -sfn $(RIME_ICE)/$$f ~/Library/Rime/$$f; done
	ln -sf $(CURDIR)/rime/default.custom.yaml ~/Library/Rime/default.custom.yaml
	ln -sf $(CURDIR)/rime/rime_ice.custom.yaml ~/Library/Rime/rime_ice.custom.yaml
	ln -sf $(CURDIR)/rime/squirrel.custom.yaml ~/Library/Rime/squirrel.custom.yaml
	ln -sf $(CURDIR)/rime/my_phrase.txt ~/Library/Rime/my_phrase.txt
	touch ~/Library/Rime/installation.yaml
	grep -q '^sync_dir:' ~/Library/Rime/installation.yaml || printf "\nsync_dir: '$(CURDIR)/rime/sync'\n" >> ~/Library/Rime/installation.yaml
	grep -q '^backup_config_files:' ~/Library/Rime/installation.yaml || printf '\nbackup_config_files: false\n' >> ~/Library/Rime/installation.yaml
	"$(SQUIRREL)" --reload

rime-sync:
	"$(SQUIRREL)" --sync

# MBP only: pushes gcloud login to macmini.local
gcloud-auth-sync:
	mkdir -p ~/Library/LaunchAgents
	sed -e 's|@HOME@|$(HOME)|g' -e 's|@DOTFILES@|$(CURDIR)|g' $(CURDIR)/launchd/local.gcloud-auth-sync.plist > ~/Library/LaunchAgents/local.gcloud-auth-sync.plist
	launchctl bootout gui/$$(id -u)/local.gcloud-auth-sync 2>/dev/null || true
	launchctl bootstrap gui/$$(id -u) ~/Library/LaunchAgents/local.gcloud-auth-sync.plist
