#!/bin/bash
set -euo pipefail

HERE="$(cd "$(dirname "$0")/.." && pwd)"
D="${1:?usage: variant-erofs.sh <device tree dir>}"
P="$HERE/prebuilt/erofs"

for f in "$D/recovery.fstab" "$D/recovery/root/system/etc/recovery.fstab.lp" "$P/Image.xz" "$P/dtbo.img" "$P/init.recovery.usb.rc"; do
  [ -f "$f" ] || { echo "missing: $f" >&2; exit 1; }
done

xz -t "$P/Image.xz"
xz -dc "$P/Image.xz" > "$D/prebuilt/Image"
cp "$P/dtbo.img" "$D/prebuilt/dtbo.img"
install -D -m 644 "$P/init.recovery.usb.rc" "$D/recovery/root/init.recovery.usb.rc"

DATA_OPT='noatime,nosuid,nodev,discard,usrquota,grpquota,fsync_mode=nobarrier,reserve_root=32768,resgid=5678'
DATA_FLG='latemount,wait,check,quota,length=-20480,fscompress'
for f in "$D/recovery.fstab" "$D/recovery/root/system/etc/recovery.fstab.lp"; do
  sed -i -E "s#^([^#[:space:]]+[[:space:]]+/data[[:space:]]+f2fs[[:space:]]+)[^[:space:]]+([[:space:]]+)[^[:space:]]+\$#\\1$DATA_OPT\\2$DATA_FLG#" "$f"
  grep -q 'fscompress' "$f"
done
echo "kernel 4.14.357 variant applied to $D"
