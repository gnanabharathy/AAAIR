# One tool per Nectar VM

This folder runs each AAAIR tool on its own Nectar VM, each with its own Caddy.
It is an alternative to the one-VM, two-tool stack described in
[`../DEPLOY.md`](../DEPLOY.md), which stays unchanged. The images are the same
(`WP2/deploy/Dockerfile` and `WP6/deploy/Dockerfile`).

| VM | Public IP | Tool | Folder |
|----|-----------|------|--------|
| `wp2` (pe026-inst-wp2) | 131.217.173.244 | WP2 Open Healthcare Dataset Explorer | `explorer/` |
| `wp6` (pe026-inst-wp6) | 131.217.174.247 | WP6.4 Course Finder | `courses/` |

## Install or update

On each VM, from a checkout or after fetching `setup.sh`:

```bash
sudo bash setup.sh explorer   # on wp2
sudo bash setup.sh courses    # on wp6
```

The script installs Docker from the Ubuntu archive, makes a shallow sparse
clone of `deploy/` and the tool's WP folder into `/opt/aaair`, builds the image
and starts the tool behind Caddy. Re-running it fetches the latest commit and
rebuilds. Set `REPO_BRANCH` to deploy from a branch other than `main`.

## Security group

Each VM needs inbound TCP 80 (and later TCP 443 and UDP 443) open to
`0.0.0.0/0`, and TCP 22 limited to your institution's range. Do not open 8765
or 8080.

## Turning on HTTPS

Each tool is served over plain HTTP on port 80 of its IP until it has a DNS
name. To switch:

1. Add a DNS `A` record for the VM in the project's `.cloud.edu.au` zone and
   wait until it resolves.
2. Make sure TCP 443 is open in the VM's security group.
3. In `explorer/Caddyfile` or `courses/Caddyfile`, replace `:80` on the site
   address line with the hostname. Commit that change, so a re-run of
   `setup.sh` keeps it.
4. Re-run `setup.sh` on the VM, or pull and run `docker compose restart caddy`
   in the tool's folder. Caddy obtains the certificate and redirects HTTP to
   HTTPS on its own.

## Operating it

```bash
cd /opt/aaair/deploy/per-vm/explorer   # or courses
docker compose ps
docker compose logs -f explorer        # or courses
docker compose logs -f caddy
```

`/healthz` on each tool returns its health: the explorer reports the number of
datasets loaded, the course finder returns `ok`.
