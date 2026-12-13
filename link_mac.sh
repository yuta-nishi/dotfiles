#!/bin/bash

DOTFILES="$HOME/ghq/github.com/yuta-nishi/dotfiles"

create_symlink() {
  mkdir -p "$(dirname "$2")"
  if ln -fs "$1" "$2"; then
    echo "Linked: $2 -> $1"
  else
    echo "Failed to link: $2 -> $1"
  fi
}

create_symlink "$DOTFILES/Brewfile" "$HOME/Brewfile"
create_symlink "$DOTFILES/.condarc" "$HOME/.condarc"
create_symlink "$DOTFILES/.gitconfig" "$HOME/.gitconfig"
create_symlink "$DOTFILES/.ideavimrc" "$HOME/.ideavimrc"
create_symlink "$DOTFILES/.vimrc" "$HOME/.vimrc"
create_symlink "$DOTFILES/.zprofile" "$HOME/.zprofile"
create_symlink "$DOTFILES/.zshenv" "$HOME/.zshenv"
create_symlink "$DOTFILES/.zshrc" "$HOME/.zshrc"
create_symlink "$DOTFILES/.rex-session.zsh" "$HOME/.rex-session.zsh"
create_symlink "$DOTFILES/.docker/config.json" "$HOME/.docker/config.json"
create_symlink "$DOTFILES/.default-npm-packages" "$HOME/.default-npm-packages"

create_symlink "$DOTFILES/.config/aerospace/" "$HOME/.config"
create_symlink "$DOTFILES/.config/bat/" "$HOME/.config"
create_symlink "$DOTFILES/.config/borders/" "$HOME/.config"
create_symlink "$DOTFILES/.config/fastfetch/" "$HOME/.config"
create_symlink "$DOTFILES/.config/htop/" "$HOME/.config"
create_symlink "$DOTFILES/.config/hermes/config.yaml" "$HOME/.hermes/config.yaml"
create_symlink "$DOTFILES/.config/hermes/skins/catppuccin-mocha.yaml" "$HOME/.hermes/skins/catppuccin-mocha.yaml"
create_symlink "$DOTFILES/.config/mise/" "$HOME/.config"
create_symlink "$DOTFILES/.config/nvim/" "$HOME/.config"
create_symlink "$DOTFILES/.config/opencode/opencode.jsonc" "$HOME/.config/opencode/opencode.jsonc"
create_symlink "$DOTFILES/.config/opencode/tui.json" "$HOME/.config/opencode/tui.json"
create_symlink "$DOTFILES/.config/agents/AGENTS.md" "$HOME/.config/opencode/AGENTS.md"
create_symlink "$DOTFILES/.pi/agent/settings.json" "$HOME/.pi/agent/settings.json"
create_symlink "$DOTFILES/.config/agents/AGENTS.md" "$HOME/.pi/agent/AGENTS.md"
create_symlink "$DOTFILES/.pi/agent/models.json" "$HOME/.pi/agent/models.json"
create_symlink "$DOTFILES/.pi/agent/models.yml" "$HOME/.pi/agent/models.yml"
create_symlink "$DOTFILES/.pi/agent/config.yml" "$HOME/.pi/agent/config.yml"
create_symlink "$DOTFILES/.pi/agent/catppuccin-mocha.json" "$HOME/.pi/agent/catppuccin-mocha.json"
create_symlink "$DOTFILES/.config/sheldon/" "$HOME/.config"
create_symlink "$DOTFILES/.config/atuin/config.toml" "$HOME/.config/atuin/config.toml"
create_symlink "$DOTFILES/.config/starship.toml" "$HOME/.config/starship.toml"
create_symlink "$DOTFILES/.config/yazi/" "$HOME/.config"
create_symlink "$DOTFILES/.config/zabrze/" "$HOME/.config"
create_symlink "$DOTFILES/.config/rex/init.lua" "$HOME/.config/rex/init.lua"
create_symlink "$DOTFILES/.config/terminal-browser/settings.json" "$HOME/.config/terminal-browser/settings.json"
create_symlink "$DOTFILES/.config/hunk/config.toml" "$HOME/.config/hunk/config.toml"
create_symlink "$DOTFILES/.config/harper-ls/dictionary.txt" "$HOME/.config/harper-ls/dictionary.txt"
create_symlink "$DOTFILES/.config/jj/config.toml" "$HOME/.config/jj/config.toml"
create_symlink "$DOTFILES/.config/k9s/config.yaml" "$HOME/.config/k9s/config.yaml"
create_symlink "$DOTFILES/.config/k9s/aliases.yaml" "$HOME/.config/k9s/aliases.yaml"
create_symlink "$DOTFILES/.config/k9s/skins/catppuccin-mocha.yaml" "$HOME/.config/k9s/skins/catppuccin-mocha.yaml"
create_symlink "$DOTFILES/.config/rumdl/rumdl.toml" "$HOME/.config/rumdl/rumdl.toml"
create_symlink "$DOTFILES/.config/zed/keymap.json" "$HOME/.config/zed/keymap.json"
create_symlink "$DOTFILES/.config/zed/settings.json" "$HOME/.config/zed/settings.json"

create_symlink "$DOTFILES/idea/keymaps/default.xml" "$HOME/Library/Application Support/JetBrains/IntelliJIdea2026.2/keymaps/default.xml"
create_symlink "$DOTFILES/idea/options/editor-font.xml" "$HOME/Library/Application Support/JetBrains/IntelliJIdea2026.2/options/editor-font.xml"
create_symlink "$DOTFILES/idea/options/terminal-font.xml" "$HOME/Library/Application Support/JetBrains/IntelliJIdea2026.2/options/terminal-font.xml"
create_symlink "$DOTFILES/datagrip/keymaps/default.xml" "$HOME/Library/Application Support/JetBrains/DataGrip2026.2/keymaps/default.xml"
create_symlink "$DOTFILES/lazygit/config.yml" "$HOME/Library/Application Support/lazygit/config.yml"

defaults write com.superlogical.rex NSUserKeyEquivalents -dict-add "Hide Rex" ""
defaults write com.superlogical.rex Workspace.balancesSplitsOnCreation -bool true

echo "All symbolic links have been created successfully."
