#!/bin/sh
set -e

DIR=~/homelab/systemd

systemctl --user link "$DIR"/*.service "$DIR"/*.timer "$DIR"/*.path
systemctl --user enable --now rename.timer status.timer backup.timer compress.path
