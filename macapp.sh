#!/bin/bash

echo "👉 Installing Homebrew (if not already installed)..."

/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Ensure brew works in this session
eval "$(/opt/homebrew/bin/brew shellenv)"

echo "👉 Updating Homebrew..."
brew update

echo "👉 Installing applications..."

brew install --cask \
  microsoft-teams \
  zoom \
  microsoft-office \
  google-chrome \
  microsoft-edge \
  visual-studio-code \
  drawio \
  chatgpt \
  iterm2 \
  rectangle \
  alt-tab \
  raycast \
  stats \
  appcleaner \
  the-unarchiver \
  bartender

echo "👉 Cleaning up..."
brew cleanup

echo "✅ Setup complete!"