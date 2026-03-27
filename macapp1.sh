#!/bin/bash

# ========= CONFIG =========
LOG_FILE="$HOME/mac_setup_$(date +%Y%m%d_%H%M%S).log"

APPS=(
  microsoft-teams
  zoom
  microsoft-office
  google-chrome
  microsoft-edge
  onedrive-cli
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

# Install Homebrew if missing
section "🍺 Checking Homebrew"

if ! command -v brew >/dev/null 2>&1; then
  log "⬇️ Installing Homebrew..."
  if /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" >> "$LOG_FILE" 2>&1; then
    log "✅ Homebrew installed"
  else
    handle_error "Homebrew installation failed"
    exit 1
  fi
else
  log "✅ Homebrew already installed"
fi

# Ensure brew works
eval "$(/opt/homebrew/bin/brew shellenv)"

# Update & upgrade
section "🔄 Updating Homebrew"
brew update >> "$LOG_FILE" 2>&1 || handle_error "brew update failed"

section "⬆️ Upgrading existing packages"
brew upgrade >> "$LOG_FILE" 2>&1 || handle_error "brew upgrade failed"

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
    if brew install --cask "$app" >> "$LOG_FILE" 2>&1; then
      log "✅ $app installed"
      SUCCESS_APPS+=("$app")
    else
      log "❌ $app installation failed"
      FAILED_APPS+=("$app")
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
