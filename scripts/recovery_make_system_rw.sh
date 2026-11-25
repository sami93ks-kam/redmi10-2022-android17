#!/system/bin/sh
# Run in OrangeFox recovery (adb push + adb shell sh) to make a GSI system_a writable.
# BEFORE: in fastbootd grow the partition, e.g.  fastboot resize-logical-partition system_a 5905580032
# Order matters: resize2fs FIRST, then unshare_blocks (otherwise e2fsck fails with no free space).
D=/dev/block/mapper/system_a
blockdev --setrw $D
e2fsck -fn $D >/dev/null 2>&1; echo clean_check=$?
resize2fs -f $D 2>&1 | tail -1
e2fsck -fy -E unshare_blocks $D >/dev/null 2>&1; echo unshare=$?
e2fsck -fn $D >/dev/null 2>&1; echo after=$?
mkdir -p /mnt/gsi
mount -t ext4 -o rw $D /mnt/gsi; echo mnt=$?
echo "System mounted rw at /mnt/gsi (e.g. /mnt/gsi/system/build.prop). Run: umount /mnt/gsi when done."
