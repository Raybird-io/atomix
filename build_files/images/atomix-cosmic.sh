#!/bin/bash
# SIDE OPTION: atomix-cosmic = Fedora COSMIC Atomic. Not the main image.
# Sourced by build.sh.

# RPM Fusion
dnf5 install -y \
  "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA}.noarch.rpm" \
  "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA}.noarch.rpm"

# Full codecs + AMD hardware video decoding
dnf5 swap -y ffmpeg-free ffmpeg --allowerasing
dnf5 install -y mesa-va-drivers-freeworld

install_list /ctx/build_files/packages/atomix-cosmic.txt

# Auto-updates: download in the background, apply on next reboot
sed -i 's/^#\?AutomaticUpdatePolicy=.*/AutomaticUpdatePolicy=stage/' /etc/rpm-ostreed.conf
systemctl enable rpm-ostreed-automatic.timer flatpak-auto-update.timer
