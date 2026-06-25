#!/usr/bin/env bash
# Installs VS Code + Continue.dev on Ubuntu from the official Microsoft apt repository.
# The Microsoft build (unlike the OSS one) can install Marketplace extensions.

set -euo pipefail

echo "=== Installing VS Code + Continue.dev ==="

if ! command -v code &>/dev/null; then
    echo "Adding Microsoft apt repository..."
    sudo apt-get update -y
    sudo apt-get install -y wget gpg apt-transport-https
    wget -qO- https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > /tmp/packages.microsoft.gpg
    sudo install -D -o root -g root -m 644 /tmp/packages.microsoft.gpg /etc/apt/keyrings/packages.microsoft.gpg
    echo "deb [arch=amd64,arm64,armhf signed-by=/etc/apt/keyrings/packages.microsoft.gpg] https://packages.microsoft.com/repos/code stable main" \
        | sudo tee /etc/apt/sources.list.d/vscode.list > /dev/null
    rm -f /tmp/packages.microsoft.gpg
    sudo apt-get update -y
    sudo apt-get install -y code
else
    echo "VS Code already installed."
fi

# Install extensions
echo ""
echo "Installing extensions..."
extensions=(
    "Continue.continue"
    "ms-python.python"
    "ms-python.vscode-pylance"
    "esbenp.prettier-vscode"
    "dbaeumer.vscode-eslint"
    "eamodio.gitlens"
    "charliermarsh.ruff"
)

# Guard each install with a timeout: a transient Marketplace stall on one
# extension must not hang the whole setup. A skipped extension can be added
# later from the Extensions view.
for ext in "${extensions[@]}"; do
    printf "  %-30s" "$ext"
    if timeout 180 code --install-extension "$ext" --force >/dev/null 2>&1; then
        echo "installed"
    else
        echo "SKIPPED (timed out/failed — add later from Extensions view)"
    fi
done

# Copy Continue.dev config
CONTINUE_DIR="$HOME/.continue"
mkdir -p "$CONTINUE_DIR"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_SRC="$SCRIPT_DIR/../configs/continue/config.json"

if [[ -f "$CONFIG_SRC" ]]; then
    cp "$CONFIG_SRC" "$CONTINUE_DIR/config.json"
    echo ""
    echo "Continue.dev config copied to $CONTINUE_DIR/config.json"
fi

echo ""
echo "VS Code + Continue.dev installed."
echo "Continue.dev connects to Ollama at localhost:11434"
