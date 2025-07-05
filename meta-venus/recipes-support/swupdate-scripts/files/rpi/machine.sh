rootfstype=ext4

# The software set in sw-description. A .swu for the layout without the two
# boot partitions has only "stable", so swupdate refuses it here, and the
# Pis with that layout refuse a .swu with only this set.
swu_set=stable-ab

# print the number of the current rootfs
get_rootfs() {
    dev=$(stat -c %d /)
    case $((dev & 7)) in
        5) echo 1 ;;
        6) echo 2 ;;
    esac
}

# print device name of specified rootfs number
get_rootdev() {
    echo /dev/mmcblk0p$(($1 + 4))
}

# boot the specified rootfs number at the next boot, through the boot
# partition that belongs to it: p2 for rootfs 1, p3 for rootfs 2. The
# user's files in it are left as they are: that is a backup too.
set_rootfs() {
    # the recover partition is mounted read-only, since it has no second copy
    mount -o remount,rw /recover || return

    echo "boot_partition=$(($1 + 1))" >/recover/autoboot.txt.new &&
        sync &&
        mv /recover/autoboot.txt.new /recover/autoboot.txt &&
        sync
    ret=$?

    mount -o remount,ro /recover
    return $ret
}

do_swupdate() {
    unlock_env
    nice -n5 swupdate "$@"
}

unlock_env() {
    : # nothing to do
}
