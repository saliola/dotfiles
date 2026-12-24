#!/bin/bash

# echo commands before execution (useful for tracing)
set -x

# exit script at first error
set -e


echo "Installing apps via brew..."

# Check for Homebrew and install if we don't have it
if test ! $(which brew); then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Add brew to the PATH
eval "$(/opt/homebrew/bin/brew shellenv)"

# Update Homebrew recipes
brew update

# Install packages listed in brewfile
brew bundle --file ./brewfile


echo "Using stow to symlink configs..."
# tmux
stow -v -t ~ tmux
git clone git@github.com:tmux-plugins/tpm.git ~/.tmux/plugins/tpm
~/.tmux/plugins/tpm/scripts/install_plugins.sh

stow -v -t ~ aerospace
stow -v -t ~ bash
stow -v -t ~ borders
stow -v -t ~ ghostty
stow -v -t ~ git
stow -v -t ~ hammerspoon
stow -v -t ~ inputrc
stow -v -t ~ karabiner
stow -v -t ~ nvim
stow -v -t ~ sage


echo "Copying preferences into ~/Library/Preferences..."
cp swipeaerospace/Library/Preferences/club.mediosz.SwipeAeroSpace.plist ~/Library/Preferences/


echo "Setting shell for $USER"
HOMEBREW_PREFIX="$(brew --prefix)"
sudo chsh -s $HOMEBREW_PREFIX/bin/bash $USER


echo "Tweaking some macOS settings"
sh macos_settings.sh


echo "Creating some symlinks in home directory"
cd ~
ln -s ~/Downloads dl
ln -s ~/Library/CloudStorage/OneDrive-UniversitedeMontreal od
ln -s ~/Library/CloudStorage/OneDrive-UQAM odu


echo "Installing miniforge/conda"
curl -L -O "https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-$(uname)-$(uname -m).sh"
bash Miniforge3-$(uname)-$(uname -m).sh -b
# conda is not on the PATH yet, so call it by its full path
~/miniforge3/bin/conda config --set changeps1 false
~/miniforge3/bin/conda config --set auto_activate_base false
