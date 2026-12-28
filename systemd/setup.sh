#!/bin/sh
set -e

DIR=$(cd "$(dirname "$0")" && pwd)

systemctl --user link "$DIR"/*.service "$DIR"/*.timer "$DIR"/*.path
systemctl --user enable --now rename.timer status.timer compress.path
