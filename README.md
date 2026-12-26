# Homelab
## Tailscale
Services are exposed via tailscale service functionality.
These services only exist in the tailnet

Example:
`tailscale serve --service=svc:jellyfin --https=443 127.0.0.1:8096`

## Funnels
Using tailscale I can funnel a handy service by doing
`sudo tailscale funnel --bg 88`

## Recyclarr
Needs `~/appdata/recyclarr/recyclarr.env` with `RECYCLARR_API_KEY` (make one with `openssl rand -hex 32`), `SONARR_API_KEY` and `RADARR_API_KEY` (both from Settings -> General in each app)
