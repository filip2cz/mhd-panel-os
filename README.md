# mhd-panel-os

Minimal Debian live disk image, prepared as a base for the MHD panel software:
<https://github.com/filip2cz/mhd-panel>.

## Build and release

Push a tag beginning with `v` (for example `v0.1.0`) to build the image. The
GitHub Actions workflow creates a **draft** release containing a raw amd64
`.img` disk image and its SHA-256 checksum, but only after a QEMU boot check
with 32-bit UEFI succeeds. The image uses Debian stable and contains no
project-specific software yet.

## Image behavior

The `.img` file is a raw, bootable disk image for BIOS and UEFI computers,
including 64-bit computers whose UEFI firmware is 32-bit (with Secure Boot
disabled on that firmware). It can be written directly to a disk or USB drive
with a disk imaging tool. It starts Debian in live mode; it does not install
Debian onto another disk, and changes made while running are not retained after
shutdown.

The build configuration is in [`auto/config`](auto/config). Package lists live
under `config/package-lists/`; this image includes the IA32 GRUB EFI modules so
the 64-bit system can start on 32-bit UEFI firmware. Add live-build hooks under
`config/hooks/` as needed.
