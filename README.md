# Aquamarine Linux

Aquamarine Linux is [Ultramarine Linux](https://ultramarine-linux.org/)'s
experience rebuilt on an immutable Fedora Atomic base with
[BlueBuild](https://bluebuild.org). It keeps what makes Ultramarine feel like
Ultramarine — Terra and the full RPM Fusion set, the Ultramarine wallpapers, the
zsh + Starship command line, the Plasma look, Taidan and `umcli` — and delivers
it as image-based desktops that update atomically.

Aquamarine 44 follows Ultramarine 44 on Fedora 44.

## Editions

| Image | Desktop | Base image | Drivers |
| --- | --- | --- | --- |
| `aquamarine` | GNOME | `blue-build/base-images/fedora-silverblue:44` | Mesa (AMD/Intel) |
| `aquamarine-nvidia` | GNOME | `.../fedora-silverblue-nvidia-open:44` | NVIDIA open, latest (Turing+) |
| `aquamarine-nvidia-580` | GNOME | `.../fedora-silverblue-nvidia:44` | NVIDIA 580 (Maxwell–Ada) |
| `aquamarine-plasma` | KDE Plasma | `blue-build/base-images/fedora-kinoite:44` | Mesa (AMD/Intel) |
| `aquamarine-plasma-nvidia` | KDE Plasma | `.../fedora-kinoite-nvidia-open:44` | NVIDIA open, latest (Turing+) |
| `aquamarine-plasma-nvidia-580` | KDE Plasma | `.../fedora-kinoite-nvidia:44` | NVIDIA 580 (Maxwell–Ada) |
| `aquamarine-xfce` | XFCE | `winblues/vauxite:44` (Vauxite) | Mesa (AMD/Intel) |
| `aquamarine-macbook` | GNOME | `.../fedora-silverblue:44` | Mesa + Broadcom Wi-Fi, FaceTime HD |
| `aquamarine-plasma-macbook` | KDE Plasma | `.../fedora-kinoite:44` | Mesa + Broadcom Wi-Fi, FaceTime HD |

Images are published under `ghcr.io/floatingskies/<image>`. The `latest` tag
always moves to the newest build of the matching recipe; the Fedora version stays
pinned per recipe.

## What's inside

- **Repositories** — Terra, Terra Mesa, Terra NVIDIA, Terra Extras and
  Ultramarine, plus RPM Fusion free, nonfree and tainted.
- **Ultramarine packages and defaults** — `ultramarine-backgrounds-*`,
  `ultramarine-system-configs-{core,desktop}`, `ultramarine-shell-config`,
  `taidan`, `taidan-default-configs`, `umcli` and `system76-scheduler`.
- **Wallpapers** — Ultramarine's wallpapers, with the `Breakthrough` wallpaper
  set as the GNOME default and applied to Plasma on first login.
- **Command line** — zsh as the default shell with Starship, fzf,
  zsh-autosuggestions, zsh-syntax-highlighting, fastfetch, btop, eza, bat,
  micro, ripgrep and fd-find.
- **Homebrew** — Linuxbrew on every edition, pre-built in the image and copied to
  `/home/linuxbrew` on first boot, with daily `brew update`/`brew upgrade` and no
  analytics.
- **Branding** — Aquamarine's logo in place of Fedora's: the `/usr/share/pixmaps`
  logos and GDM slot, the Plymouth spinner watermark, the `fedora-logos`
  vectors, the hicolor app and start-here icons, `/etc/favicon.png` and the
  bootloader logos.
- **KDE configs** — Aquamarine's teal accent colour, Ultramarine's Plasma
  theme and wallpapers, and the system76-scheduler KWin integration.
- **GNOME configs** — Ultramarine wallpaper, app indicator,   app menu, Grand Theft Focus and battery time extensions, and window buttons.
- **Codecs and drivers** — RPM Fusion `ffmpeg`/GStreamer codecs, Terra's patched
  Mesa, and NVIDIA variants for both the current open driver and the 580 driver.

## Installation

> [!WARNING]
> [This is an experimental feature](https://www.fedoraproject.org/wiki/Changes/OstreeNativeContainerStable),
> try at your own discretion.

From an existing atomic Fedora installation, first rebase to the unsigned image
to get the signing keys and policies installed:

```bash
sudo bootc switch ghcr.io/floatingskies/aquamarine:latest
sudo systemctl reboot
```

Then rebase to the signed image:

```bash
sudo bootc switch --enforce-container-sigpolicy ghcr.io/floatingskies/aquamarine:latest
sudo systemctl reboot
```

Replace `aquamarine` with `aquamarine-plasma`, `aquamarine-xfce`, or one of the
`-nvidia`/`-nvidia-580` images. Pick the NVIDIA image that matches your GPU:
`-nvidia` (nvidia-open) for Turing and newer, `-nvidia-580` for Maxwell through
Ada. On a MacBook Air (2012–2017) use `aquamarine-macbook` or
`aquamarine-plasma-macbook` instead.

## Verification

The images are signed with [Sigstore](https://www.sigstore.dev/)'s
[cosign](https://github.com/sigstore/cosign). `cosign.pub` holds the public key
of the build key; the private key exists only as the `SIGNING_SECRET` repository
secret. Verify a published image with:

```bash
cosign verify --key cosign.pub ghcr.io/floatingskies/aquamarine:latest
```

## Notes

- NVIDIA variants are not provided for the XFCE edition; Vauxite ships Mesa only.
- The MacBook variants are amd64-only builds for the MacBook Air (2012–2017):
  they add the Broadcom Wi-Fi and FaceTime HD camera akmods from RPM Fusion and
  the panel and suspend kernel arguments those machines need. There is no XFCE
  or NVIDIA MacBook build.
- `recipes/common.yml` and the fragments under `recipes/features/` are module
  lists, not full recipes, so `bluebuild validate` is meant to be run on the
  `aquamarine*.yml` recipes.

## Building

Build one recipe locally:

```bash
bluebuild build recipes/aquamarine.yml --build-driver podman
```

Validate a recipe before building:

```bash
bluebuild validate recipes/aquamarine.yml
```

The [build workflow](.github/workflows/build.yml) builds every recipe in the
matrix daily and on push, and signs the images with the `SIGNING_SECRET`
repository secret; [validate-recipes.yml](.github/workflows/validate-recipes.yml)
checks the recipes and the shell files on every change. Live ISOs are built on
demand by [build-iso.yml](.github/workflows/build-iso.yml) and published as
GitHub release assets, compressed and split into parts when one asset would
exceed GitHub's 2 GB limit.

## Layout

```
recipes/common.yml                 shared modules (repos, Ultramarine packages, tools)
recipes/aquamarine*.yml            one recipe per edition and driver variant
recipes/features/                  GNOME, Plasma and MacBook module fragments
files/dnf/aquamarine.repo          Terra, Terra subrepos and Ultramarine repos
files/system/usr/share/            branding: pixmaps, fedora-logos, Plymouth watermark, icons
files/system/etc/                  release, issue, favicon, command line config
files/system/usr/lib/os-release    Aquamarine identity
files/gnome/                       GNOME gschema overrides
files/plasma/                      Plasma config and first-login wallpaper helper
```

## Credits

Aquamarine packages come from
[Ultramarine Linux](https://github.com/Ultramarine-Linux) and
[Terra](https://github.com/terrapkg/packages) by Fyra Labs, with RPM Fusion,
Fedora, and [Vauxite](https://github.com/winblues/vauxite) for the XFCE base.
Aquamarine is built with [BlueBuild](https://github.com/blue-build). The
Ultramarine wallpapers are distributed under the licenses in their own package;
Aquamarine's logo and configuration files are MIT licensed unless noted
otherwise.
