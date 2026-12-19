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

# print the sysfs directory of the first LED named that exists: the green
# activity LED is ACT, the red power LED PWR; older kernels name them led0
# and led1
led_dir() {
    for led in "$@"; do
        if [ -d /sys/class/leds/$led ]; then
            echo /sys/class/leds/$led
            return
        fi
    done
}

do_swupdate() {
    unlock_env

    green=$(led_dir ACT led0)
    red=$(led_dir PWR led1)

    # while it updates, the red LED is off and the green one blinks fast
    if [ -n "$red" ]; then
        echo none >$red/trigger
        echo 0 >$red/brightness
    fi
    if [ -n "$green" ]; then
        echo timer >$green/trigger
        echo 100 >$green/delay_on
        echo 100 >$green/delay_off
    fi

    nice -n5 swupdate "$@" && return
    ret=$?

    # when it failed, also in the postinstall script, the red LED is on and
    # the green one off
    if [ -n "$green" ]; then
        echo none >$green/trigger
        echo 0 >$green/brightness
    fi
    if [ -n "$red" ]; then
        cat $red/max_brightness >$red/brightness
    fi

    return $ret
}

unlock_env() {
    : # nothing to do
}
