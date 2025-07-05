#!/bin/sh

mount -o remount,rw /

LAST_PART_NUM=$(parted /dev/mmcblk0 -ms unit s p | tail -n 1 | cut -f 1 -d:)

if [ $LAST_PART_NUM -ne 5 ]; then
	echo "more than five partitions already exist"
	exit 0
fi

size=$(cat /sys/class/block/mmcblk0/size)
p5=/sys/class/block/mmcblk0p5
p5_end=$(( $(cat $p5/start) + $(cat $p5/size) ))

# the rootfs on p5 has to fit in the first third of the card
if [ $((size / 3)) -lt $p5_end ]; then
	echo "sd card is too small"
	exit 1
fi

echo "MIND IT: CHANGING THE MBR!!!"
parted /dev/mmcblk0 -ms resizepart 4 100% resizepart 5 33% mkpart logical ext4 33% 66% mkpart logical ext4 66% 100%
echo "DONE!!!"

mkfs.ext4 -F /dev/mmcblk0p6
mkfs.ext4 -F /dev/mmcblk0p7

update-rc.d -f zzz-resize-sdcard remove

# Create /data/venus/installer-version
mkdir -p /data
mount -t ext4 /dev/mmcblk0p7 /data
mkdir -p /data/venus
cp /opt/victronenergy/version /data/venus/installer-version

