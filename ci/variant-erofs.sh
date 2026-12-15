#!/bin/bash
set -euo pipefail

HERE="$(cd "$(dirname "$0")/.." && pwd)"
D="${1:?usage: variant-erofs.sh <device tree dir>}"
P="$HERE/prebuilt/erofs"
P_PL=/dev/block/platform/13520000.ufs/by-name

for f in "$D/BoardConfig.mk" "$D/device.mk" "$D/recovery.fstab" "$D/recovery/root/system/etc/twrp.flags" "$P/Image.xz" "$P/dtbo.img" "$P/init.recovery.usb.rc"; do
  [ -f "$f" ] || { echo "missing: $f" >&2; exit 1; }
done

xz -t "$P/Image.xz"
xz -dc "$P/Image.xz" > "$D/prebuilt/Image"
cp "$P/dtbo.img" "$D/prebuilt/dtbo.img"
install -D -m 644 "$P/init.recovery.usb.rc" "$D/recovery/root/init.recovery.usb.rc"

grep -q '^    androidboot.selinux=permissive$' "$D/BoardConfig.mk"
sed -i 's/^    androidboot.selinux=permissive$/    androidboot.selinux=permissive \\\n    loop.max_part=7 \\\n    androidboot.super_partition=system/' "$D/BoardConfig.mk"
grep -q 'androidboot.super_partition=system' "$D/BoardConfig.mk"

grep -q '^PRODUCT_USE_DYNAMIC_PARTITIONS := false$' "$D/device.mk"
sed -i 's/^PRODUCT_USE_DYNAMIC_PARTITIONS := false$/PRODUCT_USE_DYNAMIC_PARTITIONS := true/' "$D/device.mk"
cat >> "$D/device.mk" <<'EOT'

PRODUCT_RETROFIT_DYNAMIC_PARTITIONS := true
PRODUCT_BUILD_SUPER_PARTITION := false
EOT

cat > "$D/recovery.fstab" <<EOT
#<src>                                   <mnt_point>   <type>  <mnt_flags and options>                                                                                                  <fs_mgr_flags>
system                                   /system_root  ext4    ro                                                                                                                       wait,logical
system                                   /system_root  erofs   ro                                                                                                                       wait,logical
vendor                                   /vendor       ext4    ro                                                                                                                       wait,logical
vendor                                   /vendor       erofs   ro                                                                                                                       wait,logical
product                                  /product      ext4    ro                                                                                                                       wait,logical
product                                  /product      erofs   ro                                                                                                                       wait,logical
odm                                      /odm          ext4    ro                                                                                                                       wait,logical
odm                                      /odm          erofs   ro                                                                                                                       wait,logical
$P_PL/cache      /cache        ext4    noatime,nosuid,nodev,noauto_da_alloc,discard,journal_checksum,data=ordered,errors=panic                                  wait,check
$P_PL/userdata   /data         f2fs    noatime,nosuid,nodev,discard,usrquota,grpquota,fsync_mode=nobarrier,reserve_root=32768,resgid=5678                         latemount,wait,check,quota,length=-20480,fscompress
$P_PL/userdata   /data         ext4    noatime,nosuid,nodev,noauto_da_alloc,discard,journal_checksum,data=ordered,errors=panic                                  latemount,wait,check,reservedsize=128M
$P_PL/misc       /misc         emmc    defaults                                                                                                                 defaults,first_stage_mount
EOT

cat > "$D/recovery/root/system/etc/twrp.flags" <<EOT
# mount point   fstype  device                      flags
/boot           emmc    $P_PL/boot       flags=display="Kernel Image";backup=1;flashimg=1
/recovery       emmc    $P_PL/recovery   flags=display="Recovery Image";backup=1;flashimg=1
/dtb            emmc    $P_PL/dtb        flags=display="DTB Image";backup=1;flashimg=1
/dtbo           emmc    $P_PL/dtbo       flags=display="DTBO Image";backup=1;flashimg=1
/up_param       emmc    $P_PL/up_param   flags=display="Splash Image";backup=1;flashimg=1

/system_root    ext4    $P_PL/system     flags=display="System";backup=1;wipeingui
/vendor         ext4    $P_PL/vendor     flags=display="Vendor";backup=1;wipeingui
/product        ext4    $P_PL/product    flags=display="Product (OMC)";backup=1;wipeingui
/omr            ext4    $P_PL/omr        flags=display="OMR";backup=1;wipeingui
/system_image   emmc    $P_PL/system     flags=display="System Image";backup=1;flashimg=1
/vendor_image   emmc    $P_PL/vendor     flags=display="Vendor Image";backup=1;flashimg=1
/odm_image      emmc    $P_PL/odm        flags=display="ODM Image";backup=1;flashimg=1
/product_image  emmc    $P_PL/product    flags=display="Product (OMC) Image";backup=1;flashimg=1
/omr_image      emmc    $P_PL/omr        flags=display="OMR Image";backup=1;flashimg=1

/efs            ext4    $P_PL/efs        flags=display="EFS";backup=1
/sec_efs        ext4    $P_PL/sec_efs    flags=display="Sec EFS";backup=1

/external_sd    auto    /dev/block/mmcblk0p1    /dev/block/mmcblk0  flags=display="Micro SDcard";storage;removable;wipeingui
/usb-otg        auto    /dev/block/sdf1         /dev/block/sdf      flags=display="USB-OTG";storage;removable;wipeingui
EOT
echo "kernel 4.14.357 variant applied to $D"
