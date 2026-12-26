#!/bin/sh
set -e

DIR=$(cd "$(dirname "$0")" && pwd)

sudo apt-get install -y samba
sudo install -m 644 "$DIR/smb.conf" /etc/samba/smb.conf

sudo smbpasswd -a "$USER"

sudo systemctl restart smbd
