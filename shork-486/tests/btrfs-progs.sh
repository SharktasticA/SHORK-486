#!/bin/sh

cleanup() {
    [ -n "$KEEP" ] && return
    umount /mnt/btrfs 2>/dev/null
    rm -f "$PWD/btrfs.img" /tmp/btrfs.dump
}
trap cleanup EXIT INT TERM

umount /mnt/btrfs 2>/dev/null
rm -f "$PWD/btrfs.img"

dd if=/dev/zero of="$PWD/btrfs.img" bs=1k count=131072
mkfs.btrfs -f -L TESTBTRFS "$PWD/btrfs.img"
btrfs check "$PWD/btrfs.img"
btrfs filesystem label "$PWD/btrfs.img"
btrfs filesystem label "$PWD/btrfs.img" NEWLABEL
btrfs filesystem label "$PWD/btrfs.img"
btrfs inspect-internal dump-super "$PWD/btrfs.img"
btrfs-find-root "$PWD/btrfs.img"
btrfstune -x "$PWD/btrfs.img"
btrfs-image "$PWD/btrfs.img" /tmp/btrfs.dump
btrfs check "$PWD/btrfs.img"

mkdir -p /mnt/btrfs
mount -o loop "$PWD/btrfs.img" /mnt/btrfs || exit 1
btrfs subvolume create /mnt/btrfs/sub
btrfs subvolume snapshot /mnt/btrfs/sub /mnt/btrfs/snap
btrfs subvolume list /mnt/btrfs
btrfs filesystem usage /mnt/btrfs
btrfs scrub start -B /mnt/btrfs
umount /mnt/btrfs
btrfs check "$PWD/btrfs.img"
