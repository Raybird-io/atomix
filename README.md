<div align="center">

<img src="assets/atomix-logo.svg" alt="Atomix logo" width="160">

# atomix

</div>

One repo, two Fedora Atomic images, rebuilt daily by GitHub. Your PC picks up
the new image on the next reboot.

| Image | Desktop | Base |
|---|---|---|
| `ghcr.io/raybird-io/atomix` | COSMIC (with COSMIC's own greeter, portals and keyring) | Fedora COSMIC Atomic |
| `ghcr.io/raybird-io/atomix-umbriel` | Umbriel + Dux Shell, Dux Greeter, oo7 keyring | Fedora bootc (no desktop) |

Both share the same gaming setup, apps, kernel arguments, LACT and auto-updates.
Your home folder is the same on both, so you can switch between them anytime.

## Files

| File | What it does |
|---|---|
| `build_files/packages/common.txt` | **Packages for both images.** Add a line here in most cases |
| `build_files/packages/cosmic.txt` | Packages for the COSMIC image only |
| `build_files/packages/umbriel.txt` | Packages for the Umbriel image only (desktop basics from Fedora) |
| `build_files/build.sh` | Shared setup: repos, codecs, Penguin Mail, services, auto-updates |
| `build_files/variants/<name>.sh` | Desktop setup for one image (Umbriel: COPRs, Terra, greeter, services) |
| `build_files/variants/<name>.base` | The base image for that variant |
| `build_files/fedora-version.sh` | Finds the newest stable Fedora release for each build |
| `system_files/shared/` | Files copied into both images |
| `system_files/cosmic/`, `system_files/umbriel/` | Files copied into one image only |
| `Containerfile` | Builds one image from `VARIANT`, `BASE_IMAGE` and `FEDORA_VERSION` |
| `Justfile` | Template's recipes; `build` reads `VARIANT` (default `cosmic`) |
| `.github/workflows/build.yml` | Builds both images, one job each |

`system_files/shared/` contains:
- `etc/yum.repos.d/vscode.repo`: the VS Code repo
- `usr/lib/bootc/kargs.d/10-amdgpu-overdrive.toml`: unlocks GPU undervolting
- `usr/lib/bootc/kargs.d/10-eac.toml`: IOMMU settings for Easy Anti-Cheat v2 (Fortnite)
- `etc/udev/rules.d/70-zmk-keyboard.rules`: lets you set up your ZMK keyboard without sudo
- `usr/lib/systemd/system/flatpak-auto-update.*`: daily Flatpak updates
- `usr/lib/systemd/system/flathub-setup.service`: adds Flathub on first boot
- `usr/share/atomix/flatpaks.txt` + `atomix-flatpaks.service`: Flatpak apps installed automatically at boot (Discord)
- `usr/bin/desktop-cleanup`: removes leftovers after switching desktops

`system_files/umbriel/` contains your Umbriel setup from the Bazzite repo,
unchanged: `etc/xdg/umbriel/` (config, keybinds, rules), the portal config,
the two helper scripts in `usr/libexec/` and their user services. It also has
the login screen setup (`etc/greetd/config.toml` plus the `greeter` user).

## One-time setup

1. Signing key (on Bazzite: `brew install cosign` first):
   ```bash
   COSIGN_PASSWORD="" cosign generate-key-pair
   ```
   Commit `cosign.pub`. Add the contents of `cosign.key` as repo secret
   `SIGNING_SECRET` (Settings → Secrets and variables → Actions).
   **Never commit `cosign.key`.**
2. **Actions** tab → enable workflows → push. The first build takes about 15–30 minutes per image.
3. After the first build, check both packages under your GitHub profile → **Packages**. If one is private, open it → **Package settings** → make it public, or your PC can't download it.

## Switch your PC to an image

```bash
sudo ostree admin pin 0     # keep the current system as a fallback
sudo bootc switch ghcr.io/raybird-io/atomix:latest          # COSMIC
# or
sudo bootc switch ghcr.io/raybird-io/atomix-umbriel:latest  # Umbriel
systemctl reboot
```

Switching between COSMIC and Umbriel later is the same command.

After the first switch from Bazzite:
- `rpm-ostree kargs` → check that `amdgpu.ppfeaturemask=0xffffffff` is there.
  If not: `sudo rpm-ostree kargs --append-if-missing=amdgpu.ppfeaturemask=0xffffffff` and reboot.
- Open **LACT** and set your undervolt again (settings don't carry over from Bazzite).
- Clean up leftovers from desktops you no longer use, e.g. `desktop-cleanup --from gnome`.
  Each run is a dry run first; add `--apply` when the list looks right.

### Umbriel image: first boot

- The login screen is Dux Greeter, already set up. Run `dms greeter sync` once
  to copy your DMS theme and wallpaper to it.
- If `~/.config/umbriel/` exists, Umbriel uses it **instead of** the config in the
  image. Move it away: `mv ~/.config/umbriel ~/.config/umbriel.old`
- If the login screen doesn't start: Ctrl+Alt+F3, log in, and run
  `dms-greeter install --yes`, then reboot.

Back to Bazzite anytime: `sudo bootc switch ghcr.io/raybird-io/bazzite:latest`, then reboot.

## Everyday

- **Updates:** automatic, applied on reboot. Flatpaks update daily.
- **New Fedora releases:** automatic. Each build picks the newest stable Fedora
  that has the image's base, so when Fedora 46 ships, the next nightly build moves
  you to it. If a repo (RPM Fusion, a COPR, Terra) isn't ready yet, that build fails
  and your PC stays on the last good image until it is.
- **Status:** `sudo bootc status`
- **Undo a bad update:** pick the previous boot entry, or `sudo bootc rollback`.
- **Add a package:** add a line to `packages/common.txt` (both images) or to
  `cosmic.txt` / `umbriel.txt`, commit, push.
- **Add a Flatpak app:** add its Flathub ID to `system_files/shared/usr/share/atomix/flatpaks.txt`.
  Use this for apps whose RPM installs into `/opt` (like Discord), because those fail in an image build.
- **Build one image locally:** `VARIANT=umbriel just build` (default is `cosmic`).
- **Add a third image:** add `build_files/variants/<name>.base`, `<name>.sh`,
  `packages/<name>.txt`, `system_files/<name>/`, and one entry in the matrix in
  `.github/workflows/build.yml`.

## If a build fails

Open the failed job in the **Actions** tab (each image has its own job, so one can
fail while the other works).
- `manifest unknown` → the base image for that Fedora version is missing. The log
  shows which version `fedora-version.sh` picked.
- `No match for argument: X` → package `X` doesn't exist; check the name.
- Anything else → copy the red lines and ask.

A `freeworld skipped` or `ffmpeg skipped` warning is fine; it retries on the next build.

## Things to know (Umbriel image)

- **Umbriel only has nightly builds.** If a nightly changes one of its commands, a
  helper script may stop working until it's updated.
- **Terra** is added during the build for `umbriel-nightly` only (Bazzite had it
  built in), then switched off.
- **niri** is only there to draw the login screen. It shows up as a session at
  login, but you don't need it.
- **Bazzite extras you don't get on either image:** Bazzite's gaming kernel,
  `ujust`, `uupd`, and its preinstalled tweaks. Both images use Fedora's signed kernel.
