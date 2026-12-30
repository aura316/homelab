#!/bin/env sh
# This is to be used with the systemd unit

export RESTIC_REPOSITORY=rclone:gdrive:server-backups
export RESTIC_PASSWORD_FILE="$HOME/restic-password"

NTFY_URL=http://localhost/status
CONTAINERS=$(find ~/homelab/quadlets -name '*.container' -exec basename -s .container {} +)

backup() {
    mountpoint -q /file-server &&
        restic backup "$HOME/appdata" /file-server --exclude lost+found --exclude /file-server/public/upload &&
        restic forget --keep-daily 30 --keep-monthly 6 --prune
}

# Stop containers to ensure they arent being written
systemctl --user stop $CONTAINERS
backup
result=$?
systemctl --user start $CONTAINERS

if [ $result -ne 0 ]; then
    sleep 5 # Give ntfy some time to start
    podman exec ntfy ntfy publish --quiet --title "Backup failed..." $NTFY_URL "Check journalctl --user -u backup"
fi
