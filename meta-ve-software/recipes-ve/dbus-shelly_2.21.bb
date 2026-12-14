LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${S}/LICENSE;md5=824610c0b9d5c83da2edb0fab490487f"

UPSTREAM_CHECK_GITTAGREGEX = "v(?P<pver>\S+)"
SRC_URI = "gitsm://github.com/victronenergy/dbus-shelly;branch=rein/s2python-update;protocol=https"
SRC_URI += "file://0001-tests-scale-DEVICE_IO_TIMEOUT-too.patch"
SRCREV = "02691e8324de0e30b59fba3e2a5ce1b984cded18"
S = "${WORKDIR}/git"

inherit daemontools-template gmakevelib python-compile useradd ve_package

USERADD_PACKAGES = "${PN}"
GROUPADD_PARAM:${PN} = "shelly"
USERADD_PARAM:${PN} = "--no-create-home --shell /bin/false -g shelly shelly"

RDEPENDS:${PN} = " \
    python3-aiohttp \
    python3-aioshelly \
    python3-asyncio \
    python3-core \
    python3-dbus-fast \
    python3-image \
    python3-websockets \
    python3-zeroconf \
"

DAEMONTOOLS_RUN = "setuidgid shelly ${@softlimit(d, data=100000000, stack=1000000, all=100000000)} ${bindir}/dbus_shelly.py"

# TEST ONLY: with aiovelib s2-upgrade
SRC_URI += "git://github.com/victronenergy/aiovelib.git;protocol=https;branch=s2-upgrade;name=aiovelib;destsuffix=aiovelib-s2"
SRCREV_aiovelib = "fbcd55772405f042198286a7df801ab33e73622f"
SRCREV_FORMAT = "default_aiovelib"
do_unpack[postfuncs] += "use_aiovelib_s2"
use_aiovelib_s2() {
	rm -rf ${S}/ext/aiovelib
	cp -r ${WORKDIR}/aiovelib-s2 ${S}/ext/aiovelib
}
