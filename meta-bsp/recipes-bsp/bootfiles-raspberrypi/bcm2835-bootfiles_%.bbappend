FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += "file://config.txt"

do_deploy:append() {
    cat >${DEPLOYDIR}/config.txt <<EOF
# NOTE: be careful when changing this file!
#
# Venus OS uses an A/B firmware update: there are two boot partitions and
# two copies of the rootfs, which switch together. /recover/autoboot.txt
# names the boot partition to start, and U-Boot boots the rootfs that
# belongs to it. An update replaces this file, so your changes are lost,
# unless:
#
# - you put your overlays in overlays/user and use dtoverlay=user/<name>;
# - you put your settings in config-user.txt;
# - you put your settings at the end of this file, below the line
#   "# --- Your own settings below this line are kept over updates ---".
#
# Some settings are not read from an included file such as
# config-user.txt, so they must go at the end of this file:
#
#   bootcode_delay,
#   gpu_mem, gpu_mem_256, gpu_mem_512, gpu_mem_1024,
#   total_mem,
#   sdram_freq,
#   start_x, start_debug, start_file, fixup_file,
#   uart_2ndstage.

EOF
    cat ${UNPACKDIR}/config.txt >>${DEPLOYDIR}/config.txt
    cat >>${DEPLOYDIR}/config.txt <<EOF

[all]
include config-user.txt

# --- Your own settings below this line are kept over updates ---
EOF
    chmod 640 ${DEPLOYDIR}/config.txt
    echo "dwc_otg.lpm_enable=0 console=serial0,115200 usb-storage.delay_use=20" > ${DEPLOYDIR}/cmdline.txt
}
