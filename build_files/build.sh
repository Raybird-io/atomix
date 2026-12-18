#!/bin/bash
# Steps for EVERY image. Per-image steps: images/<image>.sh
set -ouex pipefail

IMAGE="${1:?usage: build.sh <image>}"   # atomix or atomix-cosmic
FEDORA="$(rpm -E %fedora)"

# Installs every package listed in a file (# = comment)
install_list() {
  grep -vE '^\s*(#|$)' "$1" | xargs --no-run-if-empty dnf5 install -y
}

# Files for every image (system_files/ mirrors /)
cp -avf /ctx/system_files/. /
chmod +x /usr/bin/desktop-cleanup

# Repos: VS Code, LACT
rpm --import https://packages.microsoft.com/keys/microsoft.asc
curl -fsSLo /etc/yum.repos.d/lact.repo \
  "https://copr.fedorainfracloud.org/coprs/ilyaz/LACT/repo/fedora-${FEDORA}/ilyaz-LACT-fedora-${FEDORA}.repo"

# Image-specific steps
source "/ctx/build_files/images/${IMAGE}.sh"

# Shared packages
install_list /ctx/build_files/packages/all-images.txt

# Penguin Mail, from its own repo (removed after install)
curl -fsSL https://c9dev.github.io/penguin-mail/rpm/penguin-mail.repo \
  -o /etc/yum.repos.d/penguin-mail.repo
dnf5 install -y penguin-mail
rm -f /etc/yum.repos.d/penguin-mail.repo

# Mount point for Nix (store lives in /var/home/nix)
mkdir -p /nix

# Services
systemctl enable lactd.service podman.socket flathub-setup.service atomix-flatpaks.service

dnf5 clean all
