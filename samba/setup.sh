#!/bin/sh
set -e

DIR=$(cd "$(dirname "$0")" && pwd)

sudo apt-get install -y samba
sudo install -m 644 "$DIR/smb.conf" /etc/samba/smb.conf

sudo smbpasswd -a aura

sudo adduser --no-create-home --disabled-password --disabled-login others
sudo smbpasswd -a others

sudo systemctl restart smbd
