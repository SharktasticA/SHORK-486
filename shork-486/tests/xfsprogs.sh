#!/bin/sh

cleanup() {
    [ -n "$KEEP" ] && return
    umount /mnt/xfs 2>/dev/null
    rm -f "$PWD/xfs.img"
}
trap cleanup EXIT INT TERM

umount /mnt/xfs 2>/dev/null
rm -f "$PWD/xfs.img"

dd if=/dev/zero of="$PWD/xfs.img" bs=1k count=0 seek=307200
mkfs.xfs -f -L TESTXFS -m reflink=0,rmapbt=0 "$PWD/xfs.img"
xfs_repair -n "$PWD/xfs.img"
xfs_admin -l "$PWD/xfs.img"
xfs_admin -L NEWLABEL "$PWD/xfs.img"
xfs_admin -l "$PWD/xfs.img"
xfs_db -r -c "sb 0" -c "p blocksize dblocks agcount" "$PWD/xfs.img"
xfs_repair -n "$PWD/xfs.img"

mkdir -p /mnt/xfs
mount -o loop,uquota "$PWD/xfs.img" /mnt/xfs || exit 1
xfs_io -f -c "pwrite 0 1m" -c "fsync" "/mnt/xfs/testfile"
xfs_io -c "stat" -c "bmap -v" "/mnt/xfs/testfile"
xfs_bmap -v "/mnt/xfs/testfile"
xfs_quota -x -c "state" -c "report -u" /mnt/xfs
xfs_freeze -f /mnt/xfs
xfs_freeze -u /mnt/xfs
umount /mnt/xfs

dd if=/dev/zero of="$PWD/xfs.img" bs=1k count=0 seek=409600
mount -o loop "$PWD/xfs.img" /mnt/xfs || exit 1
xfs_growfs /mnt/xfs
xfs_info /mnt/xfs
umount /mnt/xfs
xfs_repair -n "$PWD/xfs.img"
