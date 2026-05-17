#!/bin/bash
# Docker + NVIDIA Container Toolkit installieren
set -e

# Docker
if ! command -v docker >/dev/null 2>&1; then
  echo ">>> Docker installieren..."
  sudo apt-get update -qq
  sudo apt-get install -y docker.io docker-compose-v2 curl ca-certificates gnupg
  sudo systemctl enable --now docker
else
  echo ">>> Docker bereits installiert: $(docker --version)"
fi

# NVIDIA Container Toolkit
if ! dpkg -l nvidia-container-toolkit >/dev/null 2>&1; then
  echo ">>> NVIDIA Container Toolkit installieren..."
  curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey \
    | sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg
  curl -s -L https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list \
    | sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' \
    | sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list >/dev/null
  sudo apt-get update -qq
  sudo apt-get install -y nvidia-container-toolkit
  sudo nvidia-ctk runtime configure --runtime=docker
  sudo systemctl restart docker
else
  echo ">>> NVIDIA Container Toolkit bereits installiert"
fi

# User in docker-Gruppe
if ! id -nG "$USER" | grep -qw docker; then
  echo ">>> $USER zur docker-Gruppe hinzufuegen..."
  sudo usermod -aG docker "$USER"
  echo "!!! Du musst dich einmal ab- und wieder anmelden, damit die Docker-Gruppe wirksam wird."
  echo "    (Oder das Script weiter laufen lassen - es nutzt sudo bei Bedarf)"
fi

# GPU-Test im Container
echo ">>> Test: GPU im Container sichtbar..."
sudo docker run --rm --gpus all nvidia/cuda:12.4.0-base-ubuntu22.04 nvidia-smi --query-gpu=name --format=csv,noheader
sudo docker rmi nvidia/cuda:12.4.0-base-ubuntu22.04 2>/dev/null || true

echo "Docker + NVIDIA-Toolkit OK"
