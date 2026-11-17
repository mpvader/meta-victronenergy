# NOTE: the recipe comes form meta-homeassistant, but they only support OE master.
# https://github.com/meta-homeassistant/meta-homeassistant/commit/1914fd1e5ce9933a05350b0bccceb33038eb5fce

SUMMARY = "Fast, correct Python JSON library supporting dataclasses, datetimes, and numpy"
HOMEPAGE = "https://github.com/ijl/orjson"
LICENSE = "MPL-2.0 & (Apache-2.0 | MIT)"
LIC_FILES_CHKSUM = " \
    file://LICENSE-APACHE;md5=1836efb2eb779966696f473ee8540542 \
    file://LICENSE-MIT;md5=b377b220f43d747efdec40d69fcaa69d \
    file://LICENSE-MPL-2.0;md5=48a3fe23ed1353e0995dadfda05ffdb6 \
"

SRC_URI += "file://fix-compilation-error-for-orjson.patch \
           file://0001-Guard-avx512-module-with-x86-target-cfg.patch \
           file://0002-Guard-x86-feature-detection-macro-in-pystrref-object.patch \
"
SRC_URI[sha256sum] = "d1de5eb04485110c5da4c657e49168995d55e076b1ce60f1a042e254f4186c4f"
require ${BPN}-crates.inc
S = "${WORKDIR}/git"

PYPI_PACKAGE = "orjson"

inherit cargo-update-recipe-crates pypi python_maturin

RDEPENDS:${PN} = "python3-zoneinfo"
