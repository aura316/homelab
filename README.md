# Homelab
## Tailscale
Services are exposed via tailscale service functionality.
These services only exist in the tailnet

Example:
`tailscale serve --service=svc:jellyfin --https=443 127.0.0.1:8096`

## Recyclarr
Needs `~/appdata/recyclarr/recyclarr.env` with `RECYCLARR_API_KEY` (make one with `openssl rand -hex 32`), `SONARR_API_KEY` and `RADARR_API_KEY`

## Ntfy
Notify publishes stuff to the following topics:
- status: For server status reports (they run daily)
- media: For sonarr/radarr stuff
- uploads: For stuff that's been uploaded to the public folder (easy way to get clickable links for stuff)

## Notes
- Scripts and systemd units have the repo path hardcoded which is annoying, so if you want to not have the repo be in ~/homelab, change the paths there.

## Backups
Backups are done via restic + rclone to a GDrive account. This needs some setup:
- Configure GDrive as a remote in rclone. This requires a client-id: <https://rclone.org/drive/#making-your-own-client-id>
- Init the repo with rclone (if needed): `restic -r rclone:gdrive:<repo-name> -p ~/restic-password init`
    - If repo exists already, no need to re-init, just ensure the password is in `~/restic-password`
