#!/bin/bash
# Atomix build: shared setup for every image, then build_files/<variant>.sh.
# Usage: build.sh <variant>   (umbridux)
set -ouex pipefail
VARIANT="${1:?usage: build.sh <variant>}"

### Shared files (system_files/shared/ -> /)
cp -avf /ctx/system_files/shared/. /

### Shared apps
# LACT: GPU undervolting and fan curves (Terra, switched off by default on Bazzite)
dnf5 install -y --enablerepo=terra lact

# Penguin Mail, native RPM so it can launch Claude Code and MCP servers.
# Repo removed after; updates come with the daily image rebuild.
curl -fsSL https://c9dev.github.io/penguin-mail/rpm/penguin-mail.repo \
  -o /etc/yum.repos.d/penguin-mail.repo
dnf5 install -y penguin-mail
rm -f /etc/yum.repos.d/penguin-mail.repo

# Mount point for Nix (store lives in /var/home/nix)
mkdir -p /nix

### Shared services
# lactd: applies GPU settings at boot
# atomix-flatpaks: installs the apps in /usr/share/atomix/flatpaks.txt
systemctl enable lactd.service podman.socket atomix-flatpaks.service

### Image-specific setup, then its files (copied last so they win)
source "/ctx/build_files/${VARIANT}.sh"
cp -avf "/ctx/system_files/${VARIANT}/." /

dnf5 clean all
