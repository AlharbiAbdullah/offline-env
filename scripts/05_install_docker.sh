#!/usr/bin/env bash
# Installs Docker Engine on Ubuntu from the official Docker apt repository.
# https://docs.docker.com/engine/install/ubuntu/

set -euo pipefail

echo "=== Installing Docker ==="

if command -v docker &>/dev/null; then
    echo "Docker already installed: $(docker --version)"
    echo "Ensuring current user is in the docker group..."
    sudo usermod -aG docker "$USER" 2>/dev/null || true
    exit 0
fi

# Add Docker's official GPG key
sudo apt-get update -y
sudo apt-get install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

# Add the Docker repository for this Ubuntu release
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt-get update -y
sudo apt-get install -y \
    docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Enable and start the daemon
sudo systemctl enable --now docker.service

# Add user to docker group (no sudo needed for docker commands)
sudo usermod -aG docker "$USER"

echo ""
docker --version
echo ""
echo "Docker installed. Log out and back in (or run 'newgrp docker') for the"
echo "group change to take effect, then verify with: docker run hello-world"
