<div align="center">

<img src="assets/atomix-logo.svg" alt="Atomix logo" width="160">

# atomix

</div>

> [!WARNING]
> **Personal image.** Built for one specific setup (AMD GPU, gaming, development)
> and changed whenever that setup does. Not a supported distribution: no support,
> no stability guarantees, and issues or requests may go unanswered. Feel free to
> read or fork it, but use it at your own risk.

Bazzite with the Umbriel compositor and Dux Shell (UmbriDux), rebuilt daily by
GitHub Actions. Updates apply on the next reboot.

```
ghcr.io/raybird-io/atomix-umbridux    base: ghcr.io/ublue-os/bazzite-gnome:stable
```

On top of Bazzite it adds Umbriel, Dux Shell and Dux Greeter, the oo7 keyring,
LACT, Penguin Mail, and kernel arguments for GPU undervolting and Easy Anti-Cheat.

## Layout

```
build_files/
  build.sh        shared steps for every Atomix image, then runs <image>.sh
  umbridux.sh     UmbriDux: base image, greetd, portals, oo7 keyring, Dux Shell, Umbriel
system_files/     copied into the image as-is (paths match the real system)
  shared/         every image
  umbridux/       UmbriDux only
```

**`system_files/shared/`**
- `usr/lib/bootc/kargs.d/`: GPU undervolting (`10-amdgpu-overdrive`) and Easy Anti-Cheat v2 (`10-eac`)
- `etc/udev/rules.d/70-zmk-keyboard.rules`: ZMK keyboard setup without sudo
- `usr/share/atomix/flatpaks.txt`: Flatpak apps installed at boot
- `usr/bin/desktop-cleanup`: removes leftovers after switching desktops

**`system_files/umbridux/`**
- `etc/xdg/umbriel/`: Umbriel config, keybinds, window rules
- `etc/xdg-desktop-portal/umbriel-portals.conf`: which portal handles what (Dux Files, oo7)
- `etc/greetd/config.toml` + `dms-greeter.conf` files: the login screen
- `usr/libexec/umbriel-helpers` + its user service: monitor setup and resize-on-move

## Common changes

- **Add a package:** add it to `umbridux.sh`, or to `build.sh` if every future image should have it.
- **Add a Flatpak app:** add its Flathub ID to `system_files/shared/usr/share/atomix/flatpaks.txt`.
- **Command-line tools and VS Code:** use Homebrew (`brew`), which Bazzite includes.
- **Build locally:** `just build`.

## Adding another image later

For example Umbriel with Noctalia instead of Dux Shell:
1. Add `build_files/noctalia.sh` (start it with a `BASE_IMAGE="..."` line).
2. Add `system_files/noctalia/` for its files.
3. Add it to the matrix in `.github/workflows/build.yml` (an example is commented there).

It gets everything in `build.sh` and `system_files/shared/` automatically.
Build it locally with `VARIANT=noctalia just build atomix-noctalia`.

## Switching to Atomix

```bash
sudo ostree admin pin 0     # keep the current system as a fallback
sudo bootc switch ghcr.io/raybird-io/atomix-umbridux:latest
systemctl reboot
```

To go back: pick the pinned entry in the boot menu, or `sudo bootc rollback`.

First boot:
- Run `dms greeter sync` once to copy the DMS theme and wallpaper to the login screen.
- A `~/.config/umbriel/` folder overrides the image's Umbriel config; move it away to use the image's.
- If the login screen doesn't start: Ctrl+Alt+F3, log in, `dms-greeter install --yes`, reboot.
- `rpm-ostree kargs` should list `amdgpu.ppfeaturemask=0xfff7ffff`; open **LACT** to check the GPU settings.

## Good to know

- **Where packages come from:** Bazzite first, then Terra (switched off, used only
  with `--enablerepo=terra`). COPRs only when there's no other source: Dux Shell
  and its apps come from Dux Labs' COPRs.
- **Bazzite stays intact:** gaming kernel, Steam, `ujust`, `uupd` (image and Flatpak
  updates), Homebrew. GNOME stays as a fallback session; greetd replaces GDM.
- **Umbriel** only has nightly builds, so a change upstream can break the helper script until it's updated.
- **niri** is only there to draw the login screen (dms-greeter doesn't support Umbriel yet).
- **Failed build:** open the job in the **Actions** tab; the installed system stays on the
  last good image. `No match for argument: X` means package `X` doesn't exist.

## Setting up a fork

1. `COSIGN_PASSWORD="" cosign generate-key-pair`, commit `cosign.pub`, and add the
   contents of `cosign.key` as repo secret `SIGNING_SECRET`. **Never commit `cosign.key`.**
2. **Actions** tab → enable workflows → push. First build: about 15–30 minutes.
3. Under **Packages**, make the image public so it can be pulled without logging in.
