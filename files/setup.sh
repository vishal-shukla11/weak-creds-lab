#!/usr/bin/env bash
# First-boot provisioner: install Docker, then bring up the intranet stack.
set -uxo pipefail
export DEBIAN_FRONTEND=noninteractive

echo "=== lab setup started: $(date -u) ==="

# Wait out any cloud-init / unattended-upgrade apt lock.
for i in $(seq 1 30); do
  if ! fuser /var/lib/dpkg/lock-frontend >/dev/null 2>&1; then break; fi
  echo "waiting for apt lock ($i)"; sleep 10
done

apt-get update -y || true
apt-get install -y curl ca-certificates || true

# Install Docker Engine + compose plugin via the official convenience script.
if ! command -v docker >/dev/null 2>&1; then
  curl -fsSL https://get.docker.com | sh
fi
systemctl enable --now docker

# Give the kernel a little more memory headroom for the DB-heavy stack.
sysctl -w vm.max_map_count=262144 || true

cd /opt/lab

# Build custom images (Jenkins w/ JCasC, Tomcat w/ manager) and start everything.
for attempt in 1 2 3; do
  echo "=== docker compose up attempt $attempt: $(date -u) ==="
  if docker compose up -d --build; then
    break
  fi
  echo "compose up failed, retrying in 30s"; sleep 30
done

docker compose ps
echo "=== lab setup finished: $(date -u) ==="
