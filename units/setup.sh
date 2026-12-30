#!/bin/sh
set -e

DIR=~/homelab/units

systemctl --user link --force "$DIR"/*/*.service "$DIR"/*/*.timer "$DIR"/*/*.path "$DIR"/*/*.socket
systemctl --user enable --force --now rename.timer status.timer backup.timer compress.path caddy-tls.socket
