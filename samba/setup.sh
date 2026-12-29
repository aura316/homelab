#!/bin/sh
set -e

SMB_FILE=~/homelab/samba/smb.conf

sudo apt-get install -y samba
sudo install -m 644 $SMB_FILE /etc/samba/smb.conf

sudo smbpasswd -a aura

sudo adduser --no-create-home --disabled-password --disabled-login others
sudo smbpasswd -a others

sudo systemctl restart smbd
