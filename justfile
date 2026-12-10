set shell := ["bash", "-euo", "pipefail", "-c"]

config_dirs := "bat delta dnsmasq ghostty git herdr nvim oh-my-posh rex tmux yazi zsh"
home_files := ".editorconfig .hushlogin .zshenv"

default:
    @just --list

setup: install link dns macos rectangle

install:
    brew bundle

upgrade:
    brew update
    brew upgrade
    brew bundle

outdated:
    brew outdated

check:
    brew bundle check --verbose
    brew doctor

cleanup *args:
    brew bundle cleanup {{ args }}

link:
    #!/usr/bin/env bash
    set -euo pipefail
    link() {
        if [[ -e "$2" && ! -L "$2" ]]; then
            echo "skip: $2 exists and is not a symlink" >&2
            return
        fi
        ln -sfn "$1" "$2"
    }
    config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
    mkdir -p "$config_home"
    for d in {{ config_dirs }}; do link "{{ justfile_directory() }}/$d" "$config_home/$d"; done
    for f in {{ home_files }}; do link "{{ justfile_directory() }}/$f" "$HOME/$f"; done
    link "{{ justfile_directory() }}/sublime" "$HOME/Library/Application Support/Sublime Text/Packages/User"

dns:
    mkdir -p "$(brew --prefix)/etc/dnsmasq.d"
    ln -sfn "${XDG_CONFIG_HOME:-$HOME/.config}/dnsmasq/dnsmasq.conf" "$(brew --prefix)/etc/dnsmasq.d/dotfiles.conf"
    sudo mkdir -p /etc/resolver
    echo "nameserver 127.0.0.1" | sudo tee /etc/resolver/test > /dev/null
    sudo brew services restart dnsmasq

traefik:
    docker network inspect traefik > /dev/null 2>&1 || docker network create traefik
    docker compose --file traefik/compose.yaml up --detach

macos:
    defaults write NSGlobalDomain KeyRepeat -int 2
    defaults write NSGlobalDomain InitialKeyRepeat -int 15
    defaults write NSGlobalDomain AppleShowAllExtensions -bool true
    defaults write com.apple.dock autohide -bool true
    defaults write com.apple.finder FXPreferredViewStyle -string Nlsv
    defaults write com.apple.AppleMultitouchTrackpad TrackpadRightClick -bool true
    defaults write com.apple.AppleMultitouchTrackpad TrackpadCornerSecondaryClick -int 2
    defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadRightClick -bool true
    defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadCornerSecondaryClick -int 2
    killall Dock Finder || true

rectangle:
    defaults import com.knollsoft.Rectangle rectangle/com.knollsoft.Rectangle.plist
    killall Rectangle || true
    open -a Rectangle

theme:
    mkdir -p {bat,delta,ghostty}/themes
    curl -Lo bat/themes/catppuccin-mocha.tmTheme https://github.com/catppuccin/bat/raw/main/themes/Catppuccin%20Mocha.tmTheme
    curl -Lo delta/themes/catppuccin.gitconfig https://github.com/catppuccin/delta/raw/main/catppuccin.gitconfig
    curl -Lo ghostty/themes/catppuccin-mocha.conf https://github.com/catppuccin/ghostty/raw/main/themes/catppuccin-mocha.conf
    curl -Lo yazi/theme.toml https://github.com/catppuccin/yazi/raw/main/themes/macchiato/catppuccin-macchiato-blue.toml
    sed -i '' 's#~/.config/yazi/Catppuccin-macchiato.tmTheme#~/.config/bat/themes/catppuccin-mocha.tmTheme#' yazi/theme.toml
    curl -Lo ghostty/cursor_warp.glsl https://github.com/sahaj-b/ghostty-cursor-shaders/raw/main/cursor_warp.glsl
