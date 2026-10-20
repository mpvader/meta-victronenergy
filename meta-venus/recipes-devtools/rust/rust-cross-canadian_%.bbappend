# The Rust target spec in the SDK links with plain arm-ve-linux-gnueabi-gcc,
# without the tune flags that $CC has, such as -mfloat-abi=hard. Without
# that flag gcc writes /lib/ld-linux.so.3 as the program interpreter, which
# Venus OS doesn't have: it uses /lib/ld-linux-armhf.so.3. Point cargo at
# target-rust-ccld, which this recipe already installs and which links
# with $CC.
#
# Upstream sets no linker for the SDK since openembedded-core commit
# d5f78816d2 ("rust: remove redundant cargo config file"). Drop this
# bbappend once upstream sets one again.
do_install:append () {
    f="${D}${base_prefix}/environment-setup.d/${RUST_TARGET_SYS}_rust.sh"
    [ -f "$f" ] || bbfatal "$f not found, check the rust-cross-canadian recipe"
    triple=$(echo ${RUST_TARGET_SYS} | tr '[:lower:]' '[:upper:]' | sed 's/-/_/g')
    echo "export CARGO_TARGET_${triple}_LINKER=\"target-rust-ccld\"" >> "$f"
}
