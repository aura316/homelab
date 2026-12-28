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