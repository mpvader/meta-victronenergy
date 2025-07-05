#!/bin/sh
#
# postinstall script of the .swu of the Raspberry Pis: copy the user's boot
# config to the boot partition just written, then boot from that one.
#
# The boot partition it boots from belongs to the rootfs it runs: p2 with p5,
# p3 with p6. The .swu wrote the other pair.

# stop the update, which then doesn't switch to the new partitions
fail() {
    echo "ab-switch: $1" >&2

    if [ -n "$newbootfiles" ]; then
        umount $newbootfiles 2>/dev/null
        rmdir $newbootfiles
    fi
    mount -o remount,ro /recover 2>/dev/null
    exit 1
}

case $(( $(stat -c %d /) & 7 )) in
    5) new=3 ;;
    6) new=2 ;;
    *) fail "unknown rootfs" ;;
esac

# the user's files are copied from the boot partition in use
mountpoint -q /bootfiles || fail "/bootfiles isn't mounted"

newbootfiles=$(mktemp -d) || fail "can't make a temporary directory"
mount -t vfat /dev/mmcblk0p$new $newbootfiles ||
    fail "can't mount the new boot partition"
for f in config-user.txt overlays/user; do
    if [ -e /bootfiles/$f ] && ! cp -r /bootfiles/$f $newbootfiles/$(dirname $f)/; then
        fail "can't copy $f"
    fi
done

# Copy the lines below this marker in config.txt as well, when both config.txt
# have it. A line edited on Windows can end in a carriage return.
marker="# --- Your own settings below this line are kept over updates ---"
if grep -q "^$marker" /bootfiles/config.txt &&
    grep -q "^$marker" $newbootfiles/config.txt; then
    awk -v m="$marker" '{ l = $0; sub(/\r$/, "", l) } f; l == m { f = 1 }' \
        /bootfiles/config.txt >>$newbootfiles/config.txt ||
        fail "can't copy the user settings of config.txt"
fi

# the recover partition is mounted read-only, since it has no second copy
mount -o remount,rw /recover || fail "can't write to /recover"

# A Raspberry Pi 3 or older starts with bootcode.bin and start.elf in p1, see
# recover-partition.bb; that start.elf reads autoboot.txt and loads the one of
# the boot partition. Update the files in p1 from the new boot partition too.
# They have no A/B copy: write all of them, then rename them, to keep the time
# they don't match short.
fw=
for f in bootcode.bin start.elf fixup.dat; do
    if [ -e /recover/$f ] && [ -e $newbootfiles/$f ] &&
        ! cmp -s $newbootfiles/$f /recover/$f; then
        cp $newbootfiles/$f /recover/$f.new || fail "can't copy $f"
        fw="$fw $f"
    fi
done
sync
for f in $fw; do
    mv /recover/$f.new /recover/$f || fail "can't rename $f"
done

echo "boot_partition=$new" >/recover/autoboot.txt.new &&
    sync &&
    mv /recover/autoboot.txt.new /recover/autoboot.txt &&
    sync ||
    fail "can't write autoboot.txt"

mount -o remount,ro /recover
umount $newbootfiles
rmdir $newbootfiles
