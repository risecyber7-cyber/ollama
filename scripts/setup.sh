#!/bin/bash
set -e

echo "Updating package lists..."
sudo apt-get update -y

echo "Upgrading installed packages..."
sudo apt-get upgrade -y

echo "Installing essential utilities and development tools..."
sudo apt-get install -y \
  curl \
  wget \
  git \
  unzip \
  zip \
  tar \
  jq \
  htop \
  tmux \
  screen \
  build-essential \
  python3 \
  python3-pip \
  python3-venv \
  ca-certificates \
  net-tools \
  iputils-ping \
  dnsutils

echo "Installing Node.js and npm..."
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs

echo "System setup complete. Installed software versions:"
python3 --version
node --version
npm --version
git --version
jq --version
