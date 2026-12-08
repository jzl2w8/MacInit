#!/bin/bash

# ========= CONFIG =========
LOG_FILE="$HOME/mac_setup_$(date +%Y%m%d_%H%M%S).log"

APPS=(
  microsoft-teams
  zoom
  claude
  claude-code
  duckduckgo
  brave-browser
  surfshark
  google-chrome
  microsoft-edge
  visual-studio-code
  drawio
  chatgpt
  iterm2
  rectangle
  alt-tab
  raycast
  stats
  appcleaner
  the-unarchiver
  bartender
)

# Command-line tools (Homebrew formulae, not casks)
FORMULAE=(
  git
  gh
)

SUCCESS_APPS=()
FAILED_APPS=()

# ========= LOGGING =========
log() {
  echo -e "$1"
  echo "$(date '+%Y-%m-%d %H:%M:%S') | $1" >> "$LOG_FILE"
}

section() {
  echo ""
  log "=============================="
  log "$1"
  log "=============================="
}

# ========= ERROR HANDLER =========
handle_error() {
  log "❌ ERROR: $1"
}

# ========= START =========
section "🚀 MAC SETUP STARTED"
log "🧾 Log file: $LOG_FILE"

# Put Homebrew on PATH if it is already installed (Apple Silicon or Intel)
load_brew() {
  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
}
load_brew

# Ask for the admin password once, up front, and keep it alive for the run.
# Homebrew and the .pkg installers (Teams, Zoom, Office) need it. Without this,
# the prompt is hidden in the log output and the script looks stuck.
section "🔐 Requesting sudo access"
if ! sudo -v; then
  handle_error "sudo access is required"
  exit 1
fi
( while true; do sudo -n true; sleep 60; kill -0 "$$" 2>/dev/null || exit; done ) &
SUDO_KEEPALIVE_PID=$!
trap 'kill "$SUDO_KEEPALIVE_PID" 2>/dev/null' EXIT

# Install Homebrew if missing
section "🍺 Checking Homebrew"

if ! command -v brew >/dev/null 2>&1; then
  log "⬇️ Installing Homebrew..."
  if NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" >> "$LOG_FILE" 2>&1; then
    log "✅ Homebrew installed"
  else
    handle_error "Homebrew installation failed"
    exit 1
  fi
else
  log "✅ Homebrew already installed"
fi

# Make sure brew is on PATH after a fresh install
load_brew

# Update & upgrade
section "🔄 Updating Homebrew"
brew update >> "$LOG_FILE" 2>&1 || handle_error "brew update failed"

# Install / upgrade apps
section "📦 Installing / Upgrading Applications"

for app in "${APPS[@]}"; do
  log "--------------------------------"
  
  if brew list --cask "$app" >/dev/null 2>&1; then
    log "🔄 $app already installed — upgrading..."
    if brew upgrade --cask "$app" >> "$LOG_FILE" 2>&1; then
      log "✅ $app upgraded"
      SUCCESS_APPS+=("$app")
    else
      log "⚠️ $app upgrade failed"
      FAILED_APPS+=("$app")
    fi
  else
    log "⬇️ Installing $app..."
    # --adopt takes over an app already copied into /Applications by hand
    if brew install --cask --adopt "$app" >> "$LOG_FILE" 2>&1; then
      log "✅ $app installed"
      SUCCESS_APPS+=("$app")
    else
      log "❌ $app installation failed"
      FAILED_APPS+=("$app")
    fi
  fi
done

for formula in "${FORMULAE[@]}"; do
  log "--------------------------------"

  if brew list --formula "$formula" >/dev/null 2>&1; then
    log "🔄 $formula already installed — upgrading..."
    if brew upgrade "$formula" >> "$LOG_FILE" 2>&1; then
      log "✅ $formula upgraded"
      SUCCESS_APPS+=("$formula")
    else
      log "⚠️ $formula upgrade failed"
      FAILED_APPS+=("$formula")
    fi
  else
    log "⬇️ Installing $formula..."
    if brew install "$formula" >> "$LOG_FILE" 2>&1; then
      log "✅ $formula installed"
      SUCCESS_APPS+=("$formula")
    else
      log "❌ $formula installation failed"
      FAILED_APPS+=("$formula")
    fi
  fi
done

# Cleanup
section "🧼 Cleaning up"
brew cleanup >> "$LOG_FILE" 2>&1 || handle_error "cleanup failed"

# ========= SUMMARY =========
section "📊 SUMMARY"

log "✅ Successful apps: ${#SUCCESS_APPS[@]}"
for app in "${SUCCESS_APPS[@]}"; do
  log "   ✔ $app"
done

log ""
log "❌ Failed apps: ${#FAILED_APPS[@]}"
for app in "${FAILED_APPS[@]}"; do
  log "   ✖ $app"
done

section "🏁 SETUP COMPLETE"
log "📄 Full log available at: $LOG_FILE"

