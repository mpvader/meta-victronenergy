#!/bin/sh
#
# Mount the boot partition the Raspberry Pi booted from on /bootfiles: p2 for
# the rootfs on p5, p3 for the one on p6. The other boot partition stays
# unmounted, since an update writes it as a raw image.

case $(( $(stat -c %d /) & 7 )) in
    5) part=2 ;;
    6) part=3 ;;
    *) exit 0 ;;
esac

mount -t vfat /dev/mmcblk0p$part /bootfiles
