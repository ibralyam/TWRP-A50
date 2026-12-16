# TWRP for Galaxy A50

TWRP 3.7.1_12 for the Samsung Galaxy A50 (SM-A505F, a50dd, Exynos 9610).
It has the modern 3.7.1 features. It adds what old installers expect from TWRP v3.
It also ships with its own installer, written in C, that checks everything before it writes.

Version string: `3.7.1_12-0-UNOFFICIAL-@ibralyam`

## Two builds, two kernels

The CI makes two zips from the same ramdisk work. They differ in the kernel, the dtbo, and how partitions are mounted.

| | `TWRP_A50.zip` | `TWRP_A50_erofs.zip` |
| --- | --- | --- |
| Kernel | Linux 4.14.194 Mint | Linux 4.14.357 |
| Samsung crypto (FMP, disk cipher, FSCRYPT_SDP) | yes | no |
| EROFS | no | yes |
| f2fs compression (LZ4, LZO, ZSTD) | no | yes |
| OverlayFS, FS-Verity, Incremental FS | no | yes |
| Inline crypto (`SCSI_UFS_CRYPTO`) | no | yes |
| NTFS, more NLS code pages | no | yes |
| `lpdump`, `lptools` | yes | yes |
| Super layout on the `system` partition (picked at boot) | ext4 only | ext4 and EROFS |
| `/system_root` mount point | yes | yes |
| `xzcat`, `unxz`, `busybox`, `/sbin/sh`, `/tmp` rw | yes | yes |
| SELinux permissive at early boot | yes | yes |

The values in the kernel rows come from the kernel config stored inside each image (`/proc/config.gz` data).
Pick the erofs zip for ROMs that use EROFS or f2fs compression.
Pick the first zip for ROMs that need the kernel 4.14.194 crypto.

## New in this build

### Compatibility for old installers

- `/system_root` mount point for ext4 and EROFS. AnyKernel3 and MultiDisabler look for it.
- `xzcat`, `unxz` and `busybox` inside recovery. Installers do not need to carry their own copy.
- `ro.ibralyam.twrp.hybrid=1`, so an installer can detect this build.
- SELinux permissive and a read-write `/tmp`.

The tools are one static arm64 applet with a built-in LZMA decoder. It is not full BusyBox.
Any other applet name goes to `toybox`.

### Super layout

At boot the recovery reads 4 bytes of the `system` partition at offset 4096.
If they are the Android super metadata magic, it swaps in `recovery.fstab.lp` and `twrp.flags.lp`. Those mount system, vendor, product and odm as `logical` partitions.
If not, the plain `recovery.fstab` stays. A missing file or a failed copy also keeps the plain files.
The kernel 4.14.194 has no EROFS, so EROFS logical partitions need the erofs zip.

### The installer

The zip has no shell script. The `update-binary` is one static arm64 C program.

- **Device check.** Accepts a50 or a50dd with model SM-A505. Rejects a50s and A507.
- **File check.** Every file is checked by CRC32 and a SHA-256 value built into the installer.
- **Dry run.** The image is decoded once without writing. It needs the `ANDROID!` header, 64 MiB or less, and no extra data.
- **Verified write.** Backup to `/tmp`, write, read back, compare hash, flush.
- **Restore.** The backup is written back if the check fails.
- **vbmeta.** Written only if the partition exists, then read back.
- **Messages.** Progress goes to the TWRP screen.

### Build and release

- A GitHub Actions workflow builds everything from source. It builds both zips.
- The build stops if `recovery.img` is over 67108864 bytes.
- The build stops if a tool, an rc line, `/system_root` or the version string is missing.
- 15 installer self tests run on every build.
- Each zip is about 25 MB. The image is stored as `recovery.img.xz` (LZMA2, CRC32).
- The zip has no 7za and no busybox.

## Tested and not tested

Tested:
- The first zip boots and works on a real A50.
- 15 installer self tests pass on an x86 host.
- First CI image: 63,494,144 bytes.

Not tested:
- The erofs zip on a real phone. It has not been built or booted yet.
- Mounting a super layout on the `system` partition, in both zips. The boot-time choice between the plain and the super layout is new.
- Restore after a failed write on a real phone.
- The `/tmp` exec flag.
- The applet with every installer.
- Phones other than me.

## Quick install

1. Boot to your current TWRP.
2. Flash `TWRP_A50.zip` or `TWRP_A50_erofs.zip`.
3. Reboot to recovery.

Do not flash the outer zip from GitHub Actions. It holds the real zip inside.
Full steps: [INSTALL.md](INSTALL.md).

## Documents

| File | What it covers |
| --- | --- |
| [INSTALL.md](INSTALL.md) | Install, update, go back |
| [FEATURES.md](FEATURES.md) | Every change in detail |
| [BUILD.md](BUILD.md) | Build it yourself with GitHub Actions |
| [TROUBLESHOOTING.md](TROUBLESHOOTING.md) | Errors and fixes |
| [CHANGELOG.md](CHANGELOG.md) | Release history |
| [SECURITY.md](SECURITY.md) | What the checks protect, and what they do not |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Bug reports and changes |
| [CREDITS.md](CREDITS.md) | Who made the parts |
| [.github/ISSUE_TEMPLATE/bug-report.md](.github/ISSUE_TEMPLATE/bug-report.md) | What to send when you report a bug |

## Repo layout

```
.github/workflows/build-twrp.yml   CI build
flasher/twrp_flasher.c             installer and applets
patches/0001-twrp-a50.patch device tree patch
tree-patched/                      patched files, already merged
ci/pack.sh                         compress, hash, build, zip
ci/variant-erofs.sh                 turns the tree into the kernel 4.14.357 build
prebuilt/erofs/                     kernel, dtbo and usb rc for the erofs build
tests/run_tests.sh                 installer self tests
zip/vbmeta.img                     AVB image (9296 bytes)
```

## Related

- Flashable ROM zips for the A50: https://github.com/ibralyam/A50-ROM
- Fingerprint (FOD) research: https://github.com/ibralyam/A50-UDFPS-AOSP

## Help

Telegram: https://t.me/ibralyam
