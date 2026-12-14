# TEST ONLY: PR #38 (s2-python 0.12) on top of its base, with aiovelib s2-upgrade
FILESEXTRAPATHS:prepend := "${THISDIR}/dbus-mqtt-integrations:"
SRCREV = "9d47342d6c666fd3d615d44a376bd6afaa9da8c5"
SRC_URI += "file://pr38.patch"
SRC_URI += "git://github.com/victronenergy/aiovelib.git;protocol=https;branch=s2-upgrade;name=aiovelib;destsuffix=aiovelib-s2"
SRCREV_aiovelib = "fbcd55772405f042198286a7df801ab33e73622f"
SRCREV_FORMAT = "default_aiovelib"
do_unpack[postfuncs] += "use_aiovelib_s2"
use_aiovelib_s2() {
	rm -rf ${S}/ext/aiovelib
	cp -r ${WORKDIR}/aiovelib-s2 ${S}/ext/aiovelib
}
