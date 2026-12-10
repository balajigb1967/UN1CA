LOG "- Using Astral kernel from local source"
# Copy Astral kernel files to TMP_DIR
EVAL "cp -a \"$SRC_DIR/../Downloads/Astral-kernel-r8q-2026-12-05_17-35/Image.gz-dtb\" \"$TMP_DIR/Image.gz-dtb\" || return 1
EVAL "cp -a \"$SRC_DIR/../Downloads/Astral-kernel-r8q-2026-12-05_17-35/dtb\" \"$TMP_DIR/dtb\" || return 1
EVAL "cp -a \"$SRC_DIR/../Downloads/Astral-kernel-r8q-2026-12-05_17-35/dtbo.img\" \"$TMP_DIR/dtbo.img\" || return 1
EVAL "cp -a \"$SRC_DIR/../Downloads/Astral-kernel-r8q-2026-12-05_17-35/vbmeta.img\" \"$TMP_DIR/vbmeta.img\" || return 1
EVAL "cp -a \"$SRC_DIR/../Downloads/Astral-kernel-r8q-2026-12-05_17-35/modules\" \"$TMP_DIR/modules\" || return 1
EVAL "cp -a \"$SRC_DIR/../Downloads/Astral-kernel-r8q-2026-12-05_17-35/ramdisk\" \"$TMP_DIR/ramdisk\" || return 1

LOG "- Decompressing kernel"
EVAL "gunzip -c \"$TMP_DIR/Image.gz-dtb\" > \"$TMP_DIR/Image\"" || return 1

LOG "- Signing dtbo.img with AVB"
if ! $TARGET_DISABLE_AVB_SIGNING; then
    EVAL "avbtool add_hash_footer --image \"$TMP_DIR/dtbo.img\" --partition_size \"25165824\" --partition_name \"dtbo\" --hash_algorithm \"sha256\" --algorithm \"SHA256_RSA4096\" --key \"$SRC_DIR/security/avb/testkey_rsa4096.pem\"" || return 1
fi

LOG "- Signing vbmeta.img with AVB"
if ! $TARGET_DISABLE_AVB_SIGNING; then
    EVAL "avbtool add_hash_footer --image \"$TMP_DIR/vbmeta.img\" --partition_size \"65536\" --partition_name \"vbmeta\" --hash_algorithm \"sha256\" --algorithm \"SHA256_RSA4096\" --key \"$SRC_DIR/security/avb/testkey_rsa4096.pem\"" || return 1
fi
