#!/bin/bash
# Atomix build. Usage: build.sh <variant>   (cosmic or umbriel)
# Shared setup lives here; desktop-specific setup in variants/<variant>.sh.
set -ouex pipefail
VARIANT="${1:?usage: build.sh <variant>}"
FEDORA="$(rpm -E %fedora)"
[[ -f "/ctx/build_files/variants/${VARIANT}.sh" ]] || { echo "Unknown variant: $VARIANT" >&2; exit 1; }

# Install every package named in a list file (one per line, # = comment)
install_list() {
  local pkgs
  pkgs=$(grep -vE '^\s*(#|$)' "$1" || true)
  [[ -n "$pkgs" ]] && echo "$pkgs" | xargs dnf5 install -y
  return 0
}

# Shared files: system_files/shared/ -> /
cp -avf /ctx/system_files/shared/. /
chmod +x /usr/bin/desktop-cleanup

# Repos: RPM Fusion, VS Code, LACT
if ! rpm -q rpmfusion-free-release &>/dev/null; then
  dnf5 install -y \
    "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA}.noarch.rpm" \
    "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA}.noarch.rpm"
fi
rpm --import https://packages.microsoft.com/keys/microsoft.asc
curl -fsSLo /etc/yum.repos.d/lact.repo \
  "https://copr.fedorainfracloud.org/coprs/ilyaz/LACT/repo/fedora-${FEDORA}/ilyaz-LACT-fedora-${FEDORA}.repo"

# Desktop-specific setup (packages, greeter, portals, keyring, services)
source "/ctx/build_files/variants/${VARIANT}.sh"

# Desktop-specific files, copied after its packages so our configs win
cp -avf "/ctx/system_files/${VARIANT}/." /
rm -f /.gitkeep

# Full codecs + AMD hardware video decoding
if rpm -q ffmpeg-free &>/dev/null; then
  dnf5 swap -y ffmpeg-free ffmpeg --allowerasing
else
  dnf5 install -y ffmpeg --allowerasing || echo "WARNING: ffmpeg skipped"
fi
if rpm -q mesa-va-drivers &>/dev/null; then
  dnf5 swap -y mesa-va-drivers mesa-va-drivers-freeworld || echo "WARNING: freeworld skipped"
else
  dnf5 install -y mesa-va-drivers-freeworld || echo "WARNING: freeworld skipped"
fi

# Shared packages
install_list /ctx/build_files/packages/common.txt

# Penguin Mail (GTK 4 mail client), from its own signed repo.
# Native RPM so it can launch Claude Code and MCP servers on the host.
# Repo removed afterwards; updates arrive with the daily image rebuild.
curl -fsSL https://c9dev.github.io/penguin-mail/rpm/penguin-mail.repo \
  -o /etc/yum.repos.d/penguin-mail.repo
dnf5 install -y penguin-mail
rm -f /etc/yum.repos.d/penguin-mail.repo

# Empty mount point for Nix (the store lives in /var/home/nix).
# Delete this line if you no longer use Nix.
mkdir -p /nix

# Shared services
systemctl enable lactd.service podman.socket flatpak-auto-update.timer flathub-setup.service atomix-flatpaks.service

# Auto-updates: download in background, apply on next reboot
if ! systemctl list-unit-files | grep -q '^uupd'; then
  sed -i 's/^#\?AutomaticUpdatePolicy=.*/AutomaticUpdatePolicy=stage/' /etc/rpm-ostreed.conf
  systemctl enable rpm-ostreed-automatic.timer
fi

dnf5 clean all
