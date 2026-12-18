#!/usr/bin/env bash
# Prints the tag to build on: newest stable Fedora with this base image,
# or "stable" for Bazzite. Never fails (falls back to FALLBACK).
set -uo pipefail

FALLBACK=45
IMAGE="${1:-quay.io/fedora-ostree-desktops/cosmic-atomic}"
log() { echo "fedora-version: $*" >&2; }

# Bazzite picks its own Fedora version
case "$IMAGE" in
  ghcr.io/ublue-os/*) echo "stable"; exit 0 ;;
esac

# Newest stable release, from Bodhi (betas are skipped)
latest=$(curl -fsS --retry 3 --max-time 30 \
    'https://bodhi.fedoraproject.org/releases/?state=current&rows_per_page=100' 2>/dev/null \
  | jq -r '.releases[] | select(.id_prefix == "FEDORA") | .version' 2>/dev/null \
  | grep -E '^[0-9]+$' | sort -n | tail -1)

# Backup source
if [[ -z "$latest" ]]; then
  latest=$(curl -fsS --retry 3 --max-time 30 https://fedoraproject.org/releases.json 2>/dev/null \
    | jq -r '.[].version' 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -1)
fi

if [[ -z "$latest" ]]; then
  log "lookup failed, using $FALLBACK"; echo "$FALLBACK"; exit 0
fi

# Use it only if the base image exists for it yet (else one version back)
for v in "$latest" "$((latest - 1))"; do
  if skopeo inspect --no-tags "docker://${IMAGE}:${v}" >/dev/null 2>&1; then
    log "using Fedora $v"; echo "$v"; exit 0
  fi
done
log "no image found, using $FALLBACK"; echo "$FALLBACK"
