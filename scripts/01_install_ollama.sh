#!/usr/bin/env bash
# Installs Ollama for local LLM inference on Ubuntu (official installer).

set -euo pipefail

echo "=== Installing Ollama ==="

if command -v ollama &>/dev/null; then
    echo "Ollama already installed: $(ollama --version)"
    exit 0
fi

# GPU note: the official installer pulls the CUDA runtime when it finds an
# NVIDIA GPU, but it does NOT install the kernel driver. Install that first
# for GPU acceleration (optional — Ollama falls back to CPU without it).
if lspci 2>/dev/null | grep -qi nvidia; then
    echo "NVIDIA GPU detected."
    if ! command -v nvidia-smi &>/dev/null; then
        echo "WARNING: NVIDIA driver not found. For GPU acceleration, install it first:"
        echo "  sudo ubuntu-drivers install        # auto-pick the right driver"
        echo "  # or: sudo apt-get install -y nvidia-driver-550"
        echo "Continuing — Ollama will run on CPU until the driver is present."
    fi
fi

# Official installer: distro-agnostic, sets up the systemd service automatically.
curl -fsSL https://ollama.com/install.sh | sh

echo "Ensuring ollama.service is enabled..."
sudo systemctl enable --now ollama.service 2>/dev/null || true

echo ""
ollama --version
echo ""
echo "Ollama installed. It serves models on http://localhost:11434"
echo "Run './08_pull_models.sh' to download models."
