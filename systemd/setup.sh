#!/bin/sh
set -e

DIR=~/homelab/systemd

systemctl --user link "$DIR"/*.service "$DIR"/*.timer "$DIR"/*.path "$DIR"/*.socket
systemctl --user enable --now rename.timer status.timer backup.timer compress.path caddy-tls.socket
