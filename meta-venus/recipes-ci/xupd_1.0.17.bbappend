# CI only: xupd 1.0.17 already has these changes; drop when
# meta-victronenergy-private removes the patches.
SRC_URI:remove = "file://0001-add-missing-include-file.patch;patchdir=${S}/ext/xup_lib file://0001-xupd.pro-only-include-getopt_long.patch"
