#!/bin/bash
set -euo pipefail

D="${1:?usage: dynamic-parts.sh <device tree dir>}"
P_PL=/dev/block/platform/13520000.ufs/by-name
ETC="$D/recovery/root/system/etc"
RC="$D/recovery/root/init.recovery.exynos9610.rc"

for f in "$D/BoardConfig.mk" "$D/device.mk" "$D/recovery.fstab" "$ETC/twrp.flags" "$RC"; do
  [ -f "$f" ] || { echo "missing: $f" >&2; exit 1; }
done

grep -q '^    androidboot.selinux=permissive$' "$D/BoardConfig.mk"
sed -i 's/^    androidboot.selinux=permissive$/    androidboot.selinux=permissive \\\n    loop.max_part=7 \\\n    androidboot.super_partition=system/' "$D/BoardConfig.mk"
grep -q 'androidboot.super_partition=system' "$D/BoardConfig.mk"

grep -q '^PRODUCT_USE_DYNAMIC_PARTITIONS := false$' "$D/device.mk"
sed -i 's/^PRODUCT_USE_DYNAMIC_PARTITIONS := false$/PRODUCT_USE_DYNAMIC_PARTITIONS := true/' "$D/device.mk"
cat >> "$D/device.mk" <<'EOT'

PRODUCT_RETROFIT_DYNAMIC_PARTITIONS := true
PRODUCT_BUILD_SUPER_PARTITION := false
EOT

{
  printf '%s\n' '#<src> <mnt_point> <type> <mnt_flags and options> <fs_mgr_flags>'
  for t in ext4 erofs; do
    echo "system   /system_root  $t  ro  wait,logical"
  done
  for n in vendor product odm; do
    for t in ext4 erofs; do
      echo "$n   /$n  $t  ro  wait,logical"
    done
  done
  grep -E '^[^#].*[[:space:]]/(data|misc|cache)[[:space:]]' "$D/recovery.fstab"
} > "$ETC/recovery.fstab.lp"

{
  grep -v -E '^/(system|vendor|product|odm|system_root)[[:space:]]' "$ETC/twrp.flags"
  cat <<EOT
/system_root    ext4    $P_PL/system     flags=display="System";backup=1;wipeingui
/vendor         ext4    $P_PL/vendor     flags=display="Vendor";backup=1;wipeingui
/product        ext4    $P_PL/product    flags=display="Product";backup=1;wipeingui
/odm            ext4    $P_PL/odm        flags=display="ODM";backup=1;wipeingui
EOT
} > "$ETC/twrp.flags.lp"
grep -q 'logical' "$ETC/recovery.fstab.lp"

L='    symlink /dev/block/platform/13520000.ufs/by-name /dev/block/by-name'
grep -qxF "$L" "$RC"
sed -i "s#^$L\$#$L\n    wait $P_PL/system 5\n    exec - root root -- /system/bin/twrp_applet lpsel $P_PL/system#" "$RC"
grep -q 'twrp_applet lpsel' "$RC"
echo "dynamic partitions applied to $D"
