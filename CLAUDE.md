# CLAUDE.md

Notes for Claude Code working in this repository.

## Nectar deployment: one tool per VM

The two public AAAIR tools each run on their own Nectar VM, each with its own
Caddy. Files are in `deploy/per-vm/` (see its README.md).

| SSH alias | Instance | Public IP | Tool | Compose folder |
|-----------|----------|-----------|------|----------------|
| `wp2` | pe026-inst-wp2 | 131.217.173.244 | WP2 Open Healthcare Dataset Explorer (Flask) | `deploy/per-vm/explorer/` |
| `wp6` | pe026-inst-wp6 | 131.217.174.247 | WP6.4 Course Finder (static pages) | `deploy/per-vm/courses/` |

- SSH: `ssh wp2` / `ssh wp6` (user `ubuntu`, key `~/.ssh/nectar_pe026`, set in
  `~/.ssh/config`).
- Install path on each VM: `/opt/aaair`. Install or update with
  `sudo bash /opt/aaair/deploy/per-vm/setup.sh explorer` (on wp2) or
  `... setup.sh courses` (on wp6).
- **HTTPS is pending a DNS name.** Both tools are served over plain HTTP on
  port 80 of their IP. To switch, replace the `:80` site address in the tool's
  `Caddyfile` with its hostname, commit, and re-run `setup.sh`. Port 443 must
  be open in the security group first.
- The older one-VM, two-tool stack (`deploy/docker-compose.yml`,
  `deploy/nectar-setup.sh`) is kept but is not what runs on these VMs.

## Conventions

- Keep deployment changes additive under `deploy/` folders. Do not modify the
  original project files (for example WP2 `api.py` and `schema.html`); hosting
  versions live in `WP2/deploy/app/`.
- Push as the `gnanabharathy` GitHub account. For `gh`, use
  `GH_TOKEN="$(gh auth token --user gnanabharathy)" gh ...`.
