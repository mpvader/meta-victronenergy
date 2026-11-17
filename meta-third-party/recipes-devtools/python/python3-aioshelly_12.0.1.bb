# NOTE: the recipe comes form meta-homeassistant, but they only support OE master.
# https://github.com/meta-homeassistant/meta-homeassistant/commit/99df21ba008269d5802c3c1077972bc6e637742f
#
# Bluetooth support is dropped, not used in Venus.

SUMMARY = "Python library to control Shelly"
HOMEPAGE = "https://github.com/home-assistant-libs/aioshelly"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=dab31a1d28183826937f4b152143a33f"

inherit pypi python_setuptools_build_meta ptest

SRC_URI[sha256sum] = "4695b2cf1caf6735687f23861c90fcb7c71114f9ce1c261a327b8bd983c3ae4e"

RDEPENDS:${PN} = " \
    python3-core \
    python3-aiohttp \
    python3-core \
    python3-orjson \
"

