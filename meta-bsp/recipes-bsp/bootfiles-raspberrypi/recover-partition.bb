LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

COMPATIBLE_MACHINE = "raspberrypi"
PACKAGE_ARCH = "${MACHINE_ARCH}"

inherit deploy nopackages

RECOVER_IMAGE_SIZE = "90000"

# The Raspberry Pi 3 and older have no EEPROM: their ROM loads bootcode.bin
# from the first FAT partition, and start.elf from there reads autoboot.txt.
# The bootloader in the EEPROM of a Pi 4 or 5 reads autoboot.txt itself.
RECOVER_BOOTFILES = ""
RECOVER_BOOTFILES:raspberrypi2 = "bootcode.bin start.elf fixup.dat"

B = "${WORKDIR}/build"

do_compile() {
    echo "boot_partition=2" > ${B}/autoboot.txt
}
do_compile[cleandirs] = "${B}"

do_deploy () {
    RECOVER_IMG=${DEPLOYDIR}/${PN}.vfat

    mkfs.vfat -S 512 -C ${RECOVER_IMG} ${RECOVER_IMAGE_SIZE}
    mcopy -i ${RECOVER_IMG} -s ${B}/* ::/

    for f in ${RECOVER_BOOTFILES}; do
        mcopy -i ${RECOVER_IMG} ${DEPLOY_DIR_IMAGE}/bcm2835-bootfiles/$f ::/
    done
}

do_deploy[depends] += " \
    bcm2835-bootfiles:do_deploy \
    dosfstools-native:do_populate_sysroot \
    mtools-native:do_populate_sysroot \
"

addtask deploy before do_package after do_install
