#!/bin/sh
set -e

DIR=$(cd "$(dirname "$0")" && pwd)

systemctl --user link "$DIR/rename.service" "$DIR/rename.timer"
systemctl --user enable --now rename.timer
systemctl --user list-timers rename.timer
