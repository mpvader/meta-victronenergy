DESCRIPTION = "raspberrypi specific reboot command to boot another partition"
COMPATIBLE_MACHINE = "raspberrypi"

SRC_URI += "file://tryboot.c"
LICENSE = "BSD-3-Clause"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/BSD-3-Clause;md5=550794465ba0ec5312d6919e203a55f9"

do_configure() {
    cp ${UNPACKDIR}/tryboot.c ${S}
}

do_compile() {
    ${CC} ${CFLAGS} ${LDFLAGS} -DMACH_${MACHINE} -static ${S}/tryboot.c -o tryboot
}

do_install() {
    install -d ${D}${sbindir}
    install -m 0755 ${B}/tryboot ${D}${sbindir}
}
