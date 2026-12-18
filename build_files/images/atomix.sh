#!/bin/bash
# MAIN IMAGE: atomix = Bazzite GNOME + Umbriel + Dux Shell.
# Sourced by build.sh.
# Bazzite brings its own codecs, Steam and updater (uupd).

# Dux Shell (DMS) + apps, from Dux Labs' COPRs.
# niri only draws the login screen (Dux Greeter can't run on Umbriel yet).
dnf5 -y copr enable duxlabs/dux-repo
dnf5 -y copr enable duxlabs/dms

dnf5 -y install \
    dms \
    dux-greeter \
    niri \
    dux-icons \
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

# Umbriel (nightly only), from Terra
dnf5 -y --enablerepo=terra install \
umbriel-nightly

# Your Umbriel setup, from umbriel/ in the repo
U=/ctx/umbriel
install -Dm644 -t /etc/xdg/umbriel           "$U"/config/*.toml
install -Dm644 "$U"/portals.conf              /etc/xdg-desktop-portal/umbriel-portals.conf
install -Dm755 -t /usr/libexec                "$U"/scripts/*
install -Dm644 -t /usr/lib/systemd/user       "$U"/services/*.service

# Start with each Umbriel session: helper scripts, DMS, oo7 keyring
systemctl --global enable umbriel-monitors.service umbriel-resize-on-move.service
systemctl --global add-wants umbriel-session.target dms.service
systemctl --global add-wants umbriel-session.target oo7-daemon.service
