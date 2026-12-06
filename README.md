# Omarchy DSH Boot Animation

An Omarchy adaptation of the open-source DeepSeek Harness boot animation from [dsh-boot-animation](https://github.com/lxj5820/dsh-boot-animation). The LUKS password screen holds the video's first frame; after disk unlock, the startup cover plays the full video in the real system.

> [中文说明](README.zh-CN.md)

## Why this project exists

Lock Screen Explorer (LSE) currently does not support the new boot screen implementation introduced in Omarchy 4.6, so boot animations selected in LSE do not take effect on Omarchy 4.6. This project provides a working boot animation implementation for Omarchy 4.6.

LSE may add support for the new boot screen implementation later. If that happens, this project's boot animation customization may no longer be needed. This project does not integrate with or maintain LSE's boot screen support.

## Requirements

- Omarchy 4.6.x on x86_64
- The `omarchy-splash` initcpio hook
- The dependencies checked by `scripts/check.sh`

Run the read-only compatibility check before installation:

```bash
./scripts/check.sh
```

## Install

Run from the project directory on the target Omarchy machine:

```bash
sudo ./scripts/install.sh
```

The installer checks dependencies, backs up the files it will replace, installs the splash files, and rebuilds the boot image. It does not reboot the machine.

## Uninstall

```bash
sudo ./scripts/uninstall.sh
```

The uninstaller restores the files saved before the first installation and rebuilds the boot image. Reboot manually to verify the restored splash.

## Companion wallpaper and lock screen media

The project also provides a desktop wallpaper (`the-frosted-valley.mp4`) and a companion lock screen animation (`harness-splash_trimmed-8x.mp4`) in `assets/desktop-media/`.

Set the wallpaper with Omarchy's native command wrapper:

```bash
./scripts/desktop-media.sh apply
```

Run it as the logged-in user, without `sudo`. Restore the wallpaper that was active before applying this one with:

```bash
./scripts/desktop-media.sh restore
```

Omarchy's native lock screen follows the current wallpaper. To use the companion video as an unlock animation, install [Lock Screen Explorer (LSE)](https://plugins.omarchy.org/plugin.html?id=io.github.sirjul1337.lock-explorer) and import/select the video there. This project provides the media file but does not integrate or maintain LSE's lock screen animation workflow.

## Documentation

- [Architecture](docs/architecture.md)
- [Installation guide](docs/installation.md)
- [Maintenance](docs/maintenance.md)
- [Implementation notes](docs/implementation-summary.md)
- [Media attribution and rights](docs/media-rights.md)
