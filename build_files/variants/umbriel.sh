#!/bin/bash
# Umbriel image (atomix-umbriel). Sourced by build.sh.
# Ported from github.com/Raybird-io/bazzite, sources kept as they were.

# Desktop basics from Fedora (Bazzite had these built in)
install_list /ctx/build_files/packages/umbriel.txt

# `dnf5 copr` needs the dnf5 plugins, which plain Fedora bootc may not have
dnf5 -y install dnf5-plugins

### Dux Modular Shell (DMS) + companion apps, from Dux Labs' own COPRs
# niri is only here to draw the DMS login screen (the greeter can't run on Umbriel yet).
# dux-repo provides quickshell; dms provides the shell itself.
dnf5 -y copr enable duxlabs/dux-repo
dnf5 -y copr enable duxlabs/dms

dnf5 -y install \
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

# Disable the COPRs so they don't stay enabled on the final image
dnf5 -y copr disable duxlabs/dms
dnf5 -y copr disable duxlabs/dux-repo

### Terra. Bazzite ships it; plain Fedora doesn't, so add it here.
# Official install command from Terra's docs. Switched off again afterwards,
# like on Bazzite, so only umbriel-nightly comes from it.
dnf5 -y install \
    --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' \
    --setopt='terra.gpgkey=https://repos.fyralabs.com/terra$releasever/key.asc' \
    terra-release
# umbriel-nightly: the compositor. Only nightly builds exist. Also pulls in its
#   screen-sharing portal (xdg-desktop-portal-umbriel-nightly) and xwayland-satellite.
# (lact comes from the shared list for both images.)
dnf5 -y --enablerepo=terra install \
    umbriel-nightly
sed -i 's/^enabled=1/enabled=0/' /etc/yum.repos.d/terra*.repo

### Services needed for Umbriel + DMS
systemctl --global enable umbriel-monitors.service umbriel-resize-on-move.service # monitor hotplugging and window resizing helpers
systemctl --global add-wants umbriel-session.target dms.service # DMS itself
systemctl --global add-wants umbriel-session.target oo7-daemon.service # Keyring secrets service for passwords

# Login screen: Bazzite had GDM; here greetd runs Dux Greeter (config in /etc/greetd/config.toml)
systemctl enable greetd.service
systemctl set-default graphical.target
