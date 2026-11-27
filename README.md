# mhd-panel-os

Minimal Debian live disk image, prepared as a base for the MHD panel software:
<https://github.com/filip2cz/mhd-panel>.

## Build and release

Push a tag beginning with `v` (for example `v0.1.0`) to build the image. The
GitHub Actions workflow creates a **draft** release containing a raw amd64
`.img` disk image and its SHA-256 checksum. The image uses Debian stable and
contains no project-specific software yet.

## Image behavior

The `.img` file is a raw, bootable disk image for BIOS and UEFI computers. It
can be written directly to a disk or USB drive with a disk imaging tool. It
starts Debian in live mode; it does not install Debian onto another disk, and
changes made while running are not retained after shutdown.

The build configuration is in [`auto/config`](auto/config). Add future package
lists under `config/package-lists/` and live-build hooks under `config/hooks/`.
