#!/usr/bin/env bash
# Installs Aider CLI coding agent on Ubuntu (via pipx, isolated venv).

set -euo pipefail

echo "=== Installing Aider ==="

if ! command -v python3 &>/dev/null; then
    echo "Python3 not found. Run 07_install_devtools.sh first."
    exit 1
fi

# Ensure pipx is available (Ubuntu 24.04 is PEP 668 externally-managed)
if ! command -v pipx &>/dev/null; then
    sudo apt-get update -y
    sudo apt-get install -y pipx
    pipx ensurepath
fi

# Install aider in its own isolated environment
pipx install aider-chat --force

# Make sure ~/.local/bin is on PATH for the current session
if [[ -d "$HOME/.local/bin" ]]; then
    case ":$PATH:" in
        *":$HOME/.local/bin:"*) : ;;
        *) export PATH="$HOME/.local/bin:$PATH" ;;
    esac
fi

echo ""
aider --version 2>/dev/null || echo "Restart terminal if 'aider' is not found (pipx ensurepath needs a new shell)."

# Copy config
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_SRC="$SCRIPT_DIR/../configs/aider/.aider.conf.yml"

if [[ -f "$CONFIG_SRC" ]]; then
    cp "$CONFIG_SRC" "$HOME/.aider.conf.yml"
    echo "Aider config copied to ~/.aider.conf.yml"
fi

echo ""
echo "Usage: cd into a project, then run:"
echo "  aider --model ollama/qwen3.5:35b"
