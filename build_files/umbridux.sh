#!/bin/bash
# UmbriDux (image "atomix-umbridux"): Umbriel + Dux Shell on Bazzite. Run by build.sh.
# Bazzite already has Steam, codecs, Terra, Flathub, Homebrew and auto-updates (uupd).

# Base image (read by `just build`)
BASE_IMAGE="ghcr.io/ublue-os/bazzite-gnome:stable"

# Login screen, portals, oo7 keyring, terminal, jq (for umbriel-helpers)
dnf5 install -y \
  greetd \
  greetd-selinux \
  xdg-desktop-portal \
  xdg-desktop-portal-gtk \
  oo7-daemon \
  oo7-portal \
  pam_oo7 \
  ptyxis \
  jq

# Dux Shell (DMS) + Dux apps, from Dux Labs' COPRs.
# niri only draws the login screen: dms-greeter doesn't support Umbriel yet.
dnf5 -y copr enable duxlabs/dux-repo
dnf5 -y copr enable duxlabs/dms
dnf5 install -y \
  dms \
  dux-greeter \
  niri \
  dux-files \
  dux-search \
  dux-calendar \
  dux-edit \
  dux-gop \
  matugen \
  cliphist \
  wl-clipboard \
  qt6-qtmultimedia
dnf5 -y copr disable duxlabs/dms
dnf5 -y copr disable duxlabs/dux-repo

# Umbriel compositor, from Terra (nightly builds only)
dnf5 install -y --enablerepo=terra umbriel-nightly

# Start with every Umbriel login: helpers, Dux Shell, keyring
systemctl --global enable umbriel-helpers.service
systemctl --global add-wants umbriel-session.target dms.service oo7-daemon.service

# Login screen: greetd + Dux Greeter instead of GDM
systemctl disable gdm.service
systemctl enable --force greetd.service
