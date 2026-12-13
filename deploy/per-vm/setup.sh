#!/usr/bin/env bash
# Set up ONE AAAIR tool, with its own Caddy, on a fresh Ubuntu 24.04 Nectar VM.
#
#   sudo bash setup.sh explorer   # WP2 Open Healthcare Dataset Explorer (VM wp2)
#   sudo bash setup.sh courses    # WP6.4 Course Finder                 (VM wp6)
#
# Fetch it first with:
#   curl -fsSL https://raw.githubusercontent.com/gnanabharathy/AAAIR/main/deploy/per-vm/setup.sh -o setup.sh
#
# Re-running updates to the latest commit of REPO_BRANCH and rebuilds.
# The tool is served on port 80 of the VM's IP until its Caddyfile gets a
# hostname; see README.md in this folder.
set -euo pipefail

TOOL="${1:-}"
REPO_URL="${REPO_URL:-https://github.com/gnanabharathy/AAAIR.git}"
REPO_BRANCH="${REPO_BRANCH:-main}"
INSTALL_DIR="${INSTALL_DIR:-/opt/aaair}"

case "$TOOL" in
  explorer) WP=WP2 ;;
  courses)  WP=WP6 ;;
  *) echo "usage: sudo bash setup.sh explorer|courses" >&2; exit 2 ;;
esac

if [ "$(id -u)" -ne 0 ]; then
  echo "Run as root (sudo)." >&2
  exit 1
fi

echo "==> Installing Docker, Compose and BuildKit from the Ubuntu archive"
export DEBIAN_FRONTEND=noninteractive
apt-get update -q
apt-get install -y -q docker.io docker-compose-v2 docker-buildx git
systemctl enable --now docker

echo "==> Fetching $WP and deploy/ from $REPO_URL ($REPO_BRANCH)"
# Sparse, shallow clone: only this tool's folder and the deploy files.
if [ -d "$INSTALL_DIR/.git" ]; then
  git -C "$INSTALL_DIR" sparse-checkout set deploy "$WP"
  git -C "$INSTALL_DIR" fetch --depth 1 origin "$REPO_BRANCH"
  git -C "$INSTALL_DIR" checkout -q -B "$REPO_BRANCH" FETCH_HEAD
else
  git clone -q --depth 1 --filter=blob:none --sparse --branch "$REPO_BRANCH" "$REPO_URL" "$INSTALL_DIR"
  git -C "$INSTALL_DIR" sparse-checkout set deploy "$WP"
fi

echo "==> Building and starting $TOOL"
cd "$INSTALL_DIR/deploy/per-vm/$TOOL"
docker compose up -d --build

echo "==> Waiting for $TOOL to report healthy"
healthy() {
  [ "$(docker inspect -f '{{.State.Health.Status}}' "$(docker compose ps -q "$TOOL")" 2>/dev/null)" = "healthy" ]
}
for _ in $(seq 1 60); do
  healthy && break
  sleep 3
done
docker compose ps
if ! healthy; then
  echo "$TOOL did not become healthy. Check: docker compose logs $TOOL" >&2
  exit 1
fi
echo "Done. $TOOL is served by Caddy on this VM (see the site address in $PWD/Caddyfile)."
