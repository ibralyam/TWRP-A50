# Features

Base: TWRP 3.7.1_12 from the `twrp-12.1` branch.

## Compared with TWRP v3 (3.7.0_9)

| Item | v3 | TWRP |
| --- | --- | --- |
| TWRP base | 3.7.0_9 | 3.7.1_12 |
| `xzcat`, `unxz`, `busybox` | no | yes |
| `/sbin/sh` | yes | yes |
| `/system_root` mount point | yes | yes |

The tools are one static arm64 program with a built-in LZMA decoder.
It is not full BusyBox. Any other applet name goes to `toybox`.

## The two builds

| Item | TWRP | TWRP erofs |
| --- | --- | --- |
| Kernel | 4.14.194 Mint | 4.14.357 |
| Built-in kernel cmdline | none | `androidboot.boot_devices=13520000.ufs androidboot.super_partition=system cgroup_disable=pressure` |
| Boot image cmdline | `androidboot.hardware=exynos9610 androidboot.selinux=permissive loop.max_part=7 androidboot.super_partition=system` | the same |
| Loop devices at boot | 8 | 48 |
| EROFS | no | yes |
| f2fs compression | no | yes |
| OverlayFS, FS-Verity, Incremental FS | no | yes |
| Device mapper snapshot and default-key | no | yes |
| Inline crypto for UFS | no | yes |
| Samsung FMP, disk cipher, FSCRYPT_SDP | yes | no |
| NTFS | no | yes |
| `PRODUCT_USE_DYNAMIC_PARTITIONS` | true (retrofit) | true (retrofit) |
| `lpdump`, `lptools` in the ramdisk | yes (CI fails if missing) | yes (CI fails if missing) |
| Partition mounts | plain by default, `logical` set chosen at boot (`lpsel`) | plain by default, `logical` set chosen at boot (`lpsel`) |
| EROFS logical partitions | no (no kernel support) | yes |
| `/data` mount options | ext4 and f2fs, no quota | f2fs with `usrquota,grpquota`, then ext4 |
| MTP mount options | `uid=2000,gid=2000` | `rmode=0770,fmode=0660,uid=1024,gid=1024,no_disconnect=1` |
| `/system_root` mount point | yes | yes |
| `xzcat`, `unxz`, `busybox` | yes | yes |
| SELinux permissive at early boot | yes | yes |
| `/tmp` remounted read-write | yes | yes |
| Marker prop `ro.ibralyam.twrp.hybrid=1` | yes | yes |
| Version name `UNOFFICIAL-@ibralyam` | yes | yes |
| 64 MB size gate and ramdisk checks in CI | yes | yes |

Both builds use the same installer. The kernel rows come from the config stored inside each image.
Why two builds: the two kernels each have features the other lacks. A kernel cannot be merged by a patch, so each one gets its own zip.

## Layout choice at boot

`twrp_applet lpsel` runs in the `on fs` rc section. It reads 4 bytes of the `system` partition at offset 4096.
The bytes `67 44 6c 61` mean Android super metadata. Then `recovery.fstab.lp` and `twrp.flags.lp` replace the plain files.
Any other result keeps the plain files. 4 self tests cover plain, missing device, super, and a missing super file.

## Kept from TWRP

Modern decryption and the AVB `vbmeta.img`.

## The installer

- Device check: a50 or a50dd, model SM-A505. It rejects a50s and A507.
- Per-file check: CRC32 and a SHA-256 value built into the installer.
- Dry run: a full decode with no write. Needs the `ANDROID!` header, 64 MiB or less, no extra data.
- Verified write: backup, write, read back, compare hash, flush.
- Restore: the backup is written back if the check fails.
- vbmeta: written only if the partition exists, then read back.
- Zip size: about 25 MB. The recovery is stored as `recovery.img.xz` (LZMA2, CRC32).
- The zip has no 7za and no busybox.

## Tested and not tested

Tested:
- The first build boots and works on a real A50.
- The installer passes 15 self tests on an x86 host.
- The CI build stays under 64 MB (63,494,144 bytes in the first run).

Not tested:
- The boot-time layout choice on a real phone, in both zips.
- The erofs build on a real phone. It has not been built or booted yet.
- Mounting a super layout on the `system` partition.
- Restore after a failed write on a real phone.
- The `/tmp` exec flag.
- The applet with every installer.
- Phones other than the author's A50.
