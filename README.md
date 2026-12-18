<div align="center">

<img src="assets/atomix-logo.svg" alt="Atomix logo" width="160">

# atomix

</div>

> **Your PC runs `atomix`** = Bazzite GNOME + Umbriel + Dux Shell.
> `atomix-cosmic` is an optional extra. If you don't use COSMIC, ignore every file with `cosmic` in its name.

| Image | What it is | |
|---|---|---|
| `ghcr.io/raybird-io/atomix` | Bazzite GNOME + Umbriel + Dux Shell | **MAIN** |
| `ghcr.io/raybird-io/atomix-cosmic` | Fedora COSMIC Atomic + gaming | side option |

Both are rebuilt daily by GitHub. The PC picks up a new image on the next reboot.

## Layout

File names match the image they build.

```
build_files/
  build.sh                steps for every image
  images/
    atomix.sh             MAIN: Bazzite + Umbriel + Dux Shell steps
    atomix.base           MAIN: base image (Bazzite GNOME)
    atomix-cosmic.sh      side option: COSMIC steps
    atomix-cosmic.base    side option: base image (Fedora COSMIC)
  packages/
    all-images.txt        packages for every image
    atomix-cosmic.txt     side option only
  fedora-version.sh       picks the Fedora version (automatic)
umbriel/                  everything Umbriel, in one place (MAIN image)
  config/                 config.toml, keybinds.toml, rules.toml
  scripts/                monitor and window helper scripts
  services/               start the scripts with Umbriel
  portals.conf            file picker and keyring portals
system_files/             copied into every image (mirrors /)
Containerfile, Justfile, .github/   build plumbing (rarely touched)
```

## Common changes

| To… | Edit |
|---|---|
| Add a package | `build_files/packages/all-images.txt` |
| Add a Flatpak app | `system_files/usr/share/atomix/flatpaks.txt` (use this for apps that install to `/opt`, like Discord) |
| Change Umbriel | `umbriel/config/*.toml` |
| Change the Umbriel helpers | `umbriel/scripts/` |
| Change the main image's build steps | `build_files/images/atomix.sh` |

**Add a new image** (e.g. `atomix-kde`):
1. `build_files/images/atomix-kde.base`: one line, its base image
2. `build_files/images/atomix-kde.sh`: its own steps (copy `atomix-cosmic.sh` to start)
3. `.github/workflows/build.yml`: add `- atomix-kde` under `image:`

Commit and push. A red ✗ in the **Actions** tab means the build failed and the PC stays on the last good image.

To try Umbriel changes without a rebuild, put them in `~/.config/umbriel/config.toml`
(include `/etc/xdg/umbriel/config.toml` from there). Note: if `~/.config/umbriel/` exists,
Umbriel uses it **instead of** the image's config.

## Switch the PC to an image

```bash
sudo ostree admin pin 0     # keep the current system as a fallback
sudo bootc switch ghcr.io/raybird-io/atomix:latest
systemctl reboot
```

Use `atomix-cosmic` for COSMIC. Your home folder stays the same.

**Already on `atomix-umbriel`?** That old name is retired. Run the switch above once to move to `atomix`.

**From the old Bazzite repo:** wait for the atomix build to go green, switch as above,
and archive `Raybird-io/bazzite` after a day or two of normal use.

**New install only:** set up the login screen once:
`dms-greeter install --yes && dms greeter sync` (undo: `dms greeter uninstall`).

After switching from another desktop: `desktop-cleanup --from gnome` shows leftovers; add `--apply` to remove them.

## Everyday

- **Updates:** automatic, applied on reboot. On atomix, Bazzite's `uupd` does this.
  To run it from Dux Shell: Settings → Software updates → Custom command: `ujust update`.
- **Status / undo:** `sudo bootc status`, `sudo bootc rollback`
- **New Fedora versions:** automatic (atomix follows Bazzite).

## One-time setup (already done)

Signing key: `COSIGN_PASSWORD="" cosign generate-key-pair`, commit `cosign.pub`, add `cosign.key`
as the repo secret `SIGNING_SECRET`. **Never commit `cosign.key`.**

## Things to know

- Umbriel only has nightly builds; a nightly can break a helper script until it's updated.
- niri is only there to draw the login screen. GNOME comes with Bazzite and only runs if you log into it.
- atomix-cosmic uses Fedora's kernel, not Bazzite's, and has no `ujust`/`uupd`.
