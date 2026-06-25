#!/usr/bin/env bash
# Installs core development tools on Ubuntu 24.04 (apt + official vendor installers).

set -euo pipefail

echo "=== Installing Dev Tools ==="

# Refresh package lists
sudo apt-get update -y

echo "Installing build essentials..."
sudo apt-get install -y build-essential curl wget git unzip ca-certificates gnupg

echo ""
echo "Git: $(git --version)"

# Python (Ubuntu 24.04 ships Python 3.12)
echo "Installing Python + tooling..."
sudo apt-get install -y python3 python3-pip python3-venv pipx
python3 --version
pipx ensurepath >/dev/null 2>&1 || true

# Node.js LTS via the official NodeSource repo (Ubuntu's apt build lags far behind)
if ! command -v node &>/dev/null; then
    echo "Installing Node.js LTS (NodeSource)..."
    curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
    sudo apt-get install -y nodejs
else
    echo "Node.js already installed."
fi
node --version

# uv (Astral) — official standalone installer, lands in ~/.local/bin
if ! command -v uv &>/dev/null; then
    echo "Installing uv..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    export PATH="$HOME/.local/bin:$PATH"
else
    echo "uv already installed."
fi
uv --version || echo "uv installed — open a new shell to pick it up on PATH."

# ripgrep, fd, jq
sudo apt-get install -y ripgrep fd-find jq

# Debian/Ubuntu ship fd as 'fdfind' to dodge a name clash. Expose it as 'fd'.
if ! command -v fd &>/dev/null && command -v fdfind &>/dev/null; then
    mkdir -p "$HOME/.local/bin"
    ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"
fi

echo ""
echo "Dev tools installed."
