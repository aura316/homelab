#!/bin/sh
set -e

REPO=$(cd "$(dirname "$0")/.." && pwd)
LAN=192.168.1.0/24

sudo apt-get update
sudo apt-get install -y podman ufw unattended-upgrades

# GPU access for Jellyfin
sudo usermod -aG render "$USER"

# Start containers at boot, without logging in
sudo loginctl enable-linger "$USER"

# Automatic container updates (AutoUpdate=registry)
systemctl --user enable podman-auto-update.timer

# Link quadlets to their folder
mkdir -p ~/.config/containers
ln -sfnT "$REPO/quadlets" ~/.config/containers/systemd

# Setup firewall settings
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow from "$LAN" comment LAN
sudo ufw --force enable
sudo ufw status verbose

echo "Done. Reboot to start the containers"
