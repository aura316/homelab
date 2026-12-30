#!/bin/env sh
# This is to be used with the systemd unit

CONTAINERS=$(find ~/homelab/quadlets -name '*.container' -exec basename -s .container {} + | sort)
NTFY_URL=http://localhost/status

containers() {
    for container in $CONTAINERS; do
        echo "$container: $(systemctl --user is-active "$container")"
    done
}

disks() {
    for disk in / /file-server /media-server; do
        if mountpoint -q "$disk"; then
            echo "$disk: mounted, $(df --output=pcent "$disk" | tail -n 1 | tr -d ' ') used"
        else
            echo "$disk: not mounted"
        fi
    done
}

system() {
    uptime -p
    # Second line of vmstat is the usage over the last second, column 15 is idle %
    vmstat 1 2 | tail -n 1 | awk '{ print "cpu: " 100 - $15 "% used" }'
    sensors | awk '/^Package/ { print "cpu temp: " $4 }'
    free -h | awk '/^Mem:/ { print "memory: " $3 " of " $2 " used" }'
}

report="Containers
$(containers)

Disks
$(disks)

System
$(system)"

# If ntfy fails to start, it's nice to have this logged so I can see what's up via journalctl
echo "$report"

podman exec ntfy ntfy publish --quiet --title "Server status 🐰" $NTFY_URL "$report"
