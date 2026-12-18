#!/usr/bin/env bash
# Prints the newest *stable* Fedora release that has the given base image
# (default: COSMIC Atomic). Usage: fedora-version.sh [base-image]
# Used by `just build` so the image moves to each new Fedora release on its own.
# Never fails: if every lookup breaks, it prints FALLBACK.
set -uo pipefail

FALLBACK=45   # only used if Fedora's servers can't be reached
IMAGE="${1:-quay.io/fedora-ostree-desktops/cosmic-atomic}"   # base image to check

log() { echo "fedora-version: $*" >&2; }

# 1. Ask Fedora's update system (Bodhi) for the current stable releases.
#    Branched/beta releases are "pending" there, so they're never picked.
latest=$(curl -fsS --retry 3 --max-time 30 \
    'https://bodhi.fedoraproject.org/releases/?state=current&rows_per_page=100' 2>/dev/null \
  | jq -r '.releases[] | select(.id_prefix == "FEDORA") | .version' 2>/dev/null \
  | grep -E '^[0-9]+$' | sort -n | tail -1)

# 2. Backup source: Fedora's release list (skips "Beta" entries).
if [[ -z "$latest" ]]; then
  latest=$(curl -fsS --retry 3 --max-time 30 https://fedoraproject.org/releases.json 2>/dev/null \
    | jq -r '.[].version' 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -1)
fi

if [[ -z "$latest" ]]; then
  log "lookup failed, using fallback $FALLBACK"
  echo "$FALLBACK"; exit 0
fi

# 3. Make sure the COSMIC image for that release exists. On release day it
#    can lag a little behind, so step back one version if needed.
if command -v skopeo >/dev/null; then
  for v in "$latest" "$((latest - 1))"; do
    if skopeo inspect --no-tags "docker://${IMAGE}:${v}" >/dev/null 2>&1; then
      log "using Fedora $v"; echo "$v"; exit 0
    fi
  done
  log "no image found for $latest or $((latest - 1)), using fallback $FALLBACK"
  echo "$FALLBACK"; exit 0
fi

log "using Fedora $latest (skopeo missing, image not checked)"
echo "$latest"
