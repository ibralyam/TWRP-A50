# Changelog

## Unreleased

- Dynamic partitions in both zips: `lpdump`, `lptools`, and a `logical` fstab chosen at boot when the `system` partition holds super metadata (`twrp_applet lpsel`, 4 self tests).
- Renamed to plain TWRP: `TWRP_A50.zip` and `TWRP_A50_erofs.zip`. The marker prop `ro.ibralyam.twrp.hybrid` stays.
- CI: fixed the rc check for the marker prop. It looked for `=` and the rc uses a space.
- New zip `TWRP_A50_erofs.zip`: Linux 4.14.357, EROFS, f2fs compression, OverlayFS, FS-Verity, inline crypto, NTFS.
- erofs build: dynamic partitions, `logical` mounts for system, vendor, product and odm, `lpdump` and `lptools`.
- erofs build: `loop.max_part=7`, `androidboot.super_partition=system`, new MTP mount options.
- CI builds both zips. The erofs step cannot break the first zip.
- Not tested on a phone yet.
- Version name `3.7.1_12-0-UNOFFICIAL-@ibralyam` (needs a CI check).
- CI fails if the version string is missing from the recovery binary.
- Fixed the patch file. It held the workflow text by mistake.
- Fixed the ramdisk check. It now reads `system/etc/recovery.fstab`.

## First build

- TWRP 3.7.1_12 base from the `twrp-12.1` branch.
- Added `/system_root` for ext4 and EROFS.
- Added `xzcat`, `unxz` and `busybox`.
- SELinux permissive, `/tmp` remount and the marker prop.
- 64 MB size gate. First image: 63,494,144 bytes.
- C installer with device check, hash check, dry run, verified write and restore.
- Zip size about 25 MB.
