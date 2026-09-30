DESCRIPTION = "Venus platform"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

DEPENDS = "dbus libevdev iptables qtbase udev"
RDEPENDS:${PN} += "can-utils connman flashmq mk2vsc qtbase-plugin-qopensslbackend socketcand"

# a container's network is managed by its runtime, not by connman
RDEPENDS:${PN}:remove:container-gx = "connman"

# without connman the package differs from the GX one with the same tune
PACKAGE_ARCH:container-gx = "${MACHINE_ARCH}"

UPSTREAM_CHECK_GITTAGREGEX = "v(?P<pver>\S+)"
SRC_URI = " \
    gitsm://github.com/nmbath/venus-platform.git;branch=mbath/venus-app-manager;protocol=https \
    file://can.inc \
    file://venus_dbus_bridge_template.conf \
    file://venus_rpc_bridge_template.conf \
    file://0001-Revert-Disable-shelly-service-by-default.patch \
"
SRCREV = "ec81700b88e18323207785cf7a5752f879d7dc42"
S = "${WORKDIR}/git"

DAEMONTOOLS_RUN = "${@softlimit(d, data=100000000, stack=1000000, all=100000000)} ${bindir}/venus-platform"

inherit daemontools pkgconfig qmakeve

do_install:append() {
    install -d ${D}/${DAEMONTOOLS_TEMPLATE_CONF_DIR}
    install -m 644 ${UNPACKDIR}/can.inc ${D}/${DAEMONTOOLS_TEMPLATE_CONF_DIR}

    install -d "${D}/${bindir}"
    install -m 755 ${S}/svectl "${D}/${bindir}"

    install -d ${D}${datadir}/flashmq
    install ${UNPACKDIR}/venus_dbus_bridge_template.conf ${D}${datadir}/flashmq
    install ${UNPACKDIR}/venus_rpc_bridge_template.conf ${D}${datadir}/flashmq
}

FILES:${PN} += "${datadir}"
