LOG "- Using Astral kernel from local source (if available)"
# Copy Astral kernel files to TMP_DIR if the local source directory exists.
# On CI runners the local Astral kernel is not available; in that case the
# stock firmware kernel (already staged by create_work_dir.sh) is used instead.
ASTRAL_KERNEL_DIR="$SRC_DIR/../Downloads/Astral-kernel-r8q-2026-12-05_17-35"
if [ -d "$ASTRAL_KERNEL_DIR" ]; then
    EVAL "cp -a \"$ASTRAL_KERNEL_DIR/Image.gz-dtb\" \"$TMP_DIR/Image.gz-dtb\"" || return 1
    EVAL "cp -a \"$ASTRAL_KERNEL_DIR/dtb\" \"$TMP_DIR/dtb\"" || return 1
    EVAL "cp -a \"$ASTRAL_KERNEL_DIR/dtbo.img\" \"$TMP_DIR/dtbo.img\"" || return 1
    EVAL "cp -a \"$ASTRAL_KERNEL_DIR/vbmeta.img\" \"$TMP_DIR/vbmeta.img\"" || return 1
    EVAL "cp -a \"$ASTRAL_KERNEL_DIR/modules\" \"$TMP_DIR/modules\"" || return 1
    EVAL "cp -a \"$ASTRAL_KERNEL_DIR/ramdisk\" \"$TMP_DIR/ramdisk\"" || return 1
else
    LOG "! Astral kernel directory not found at $ASTRAL_KERNEL_DIR, using stock firmware kernel"
fi

LOG "- Decompressing kernel"
if [ -f "$TMP_DIR/Image.gz-dtb" ]; then
    EVAL "gunzip -c \"$TMP_DIR/Image.gz-dtb\" > \"$TMP_DIR/Image\"" || return 1
fi

LOG "- Signing dtbo.img with AVB"
if ! $TARGET_DISABLE_AVB_SIGNING; then
    if [ -f "$TMP_DIR/dtbo.img" ]; then
        EVAL "avbtool add_hash_footer --image \"$TMP_DIR/dtbo.img\" --partition_size \"25165824\" --partition_name \"dtbo\" --hash_algorithm \"sha256\" --algorithm \"SHA256_RSA4096\" --key \"$SRC_DIR/security/avb/testkey_rsa4096.pem\"" || return 1
    fi
fi

LOG "- Signing vbmeta.img with AVB"
if ! $TARGET_DISABLE_AVB_SIGNING; then
    if [ -f "$TMP_DIR/vbmeta.img" ]; then
        EVAL "avbtool add_hash_footer --image \"$TMP_DIR/vbmeta.img\" --partition_size \"65536\" --partition_name \"vbmeta\" --hash_algorithm \"sha256\" --algorithm \"SHA256_RSA4096\" --key \"$SRC_DIR/security/avb/testkey_rsa4096.pem\"" || return 1
    fi
fi
