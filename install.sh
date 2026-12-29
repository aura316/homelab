#!/bin/sh
set -e

QUADLETS_DIR=~/homelab/quadlets
LAN=192.168.1.0/24

sudo apt-get update
sudo apt-get install -y podman ufw unattended-upgrades ffmpeg lm-sensors restic rclone

# Enable automatic updates
sudo dpkg-reconfigure unattended-upgrades

# GPU access for Jellyfin
sudo usermod -aG render "$USER"

# Start containers at boot, without logging in
sudo loginctl enable-linger "$USER"

# By default, rootless quadlets wait at boot until network-online.target is active.
# At least on debian nothing brings up this service, so the containers stall for the default systemd timeout.
# So I just bring this unit up when multi-user is active (kinda hacky), but this could make containers start when there's no network.
# So ifupdown-wait-online makes the network-online wait until there is actually network.
sudo systemctl enable ifupdown-wait-online.service
sudo systemctl add-wants multi-user.target network-online.target

# Automatic container updates
systemctl --user enable podman-auto-update.timer

# Link quadlets to their folder
mkdir -p ~/.config/containers
ln -sfnT $QUADLETS_DIR ~/.config/containers/systemd

# Setup firewall settings
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow from "$LAN" comment LAN
sudo ufw allow 8443/tcp comment 'Caddy public files' # Required for public caddy clips
sudo ufw --force enable
sudo ufw status verbose

echo "Done. Reboot to start the containers"
