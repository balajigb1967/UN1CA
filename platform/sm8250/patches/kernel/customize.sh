LOG_STEP_IN "- Processing Astral Kernel for SM8250 (S20 FE 5G r8q)"

# Copy Astral kernel files from local source
ASTRAL_KERNEL_DIR="$SRC_DIR/../../Astral-kernel-r8q-2026-12-05_17-35"

LOG "- Copying Astral kernel files..."
EVAL "mkdir -p \"$WORK_DIR/kernel\""
EVAL "cp -a \"$ASTRAL_KERNEL_DIR/Image.gz-dtb\" \"$WORK_DIR/kernel/Image.gz-dtb\"" || return 1
EVAL "cp -a \"$ASTRAL_KERNEL_DIR/dtb\" \"$WORK_DIR/kernel/dtb\"" || return 1
EVAL "cp -a \"$ASTRAL_KERNEL_DIR/dtbo.img\" \"$WORK_DIR/kernel/dtbo.img\"" || return 1
EVAL "cp -a \"$ASTRAL_KERNEL_DIR/vbmeta.img\" \"$WORK_DIR/kernel/vbmeta.img\"" || return 1
EVAL "cp -a \"$ASTRAL_KERNEL_DIR/modules\" \"$WORK_DIR/kernel/modules\"" || return 1
EVAL "cp -a \"$ASTRAL_KERNEL_DIR/ramdisk\" \"$WORK_DIR/kernel/ramdisk\"" || return 1

LOG "- Decompressing kernel..."
EVAL "gunzip -c \"$WORK_DIR/kernel/Image.gz-dtb\" > \"$WORK_DIR/kernel/Image\"" || return 1

LOG "- Signing dtbo.img with AVB..."
if ! $TARGET_DISABLE_AVB_SIGNING; then
    EVAL "avbtool add_hash_footer --image \"$WORK_DIR/kernel/dtbo.img\" --partition_size \"25165824\" --partition_name \"dtbo\" --hash_algorithm \"sha256\" --algorithm \"SHA256_RSA4096\" --key \"$SRC_DIR/security/avb/testkey_rsa4096.pem\"" || return 1
fi

LOG "- Signing vbmeta.img with AVB..."
if ! $TARGET_DISABLE_AVB_SIGNING; then
    EVAL "avbtool add_hash_footer --image \"$WORK_DIR/kernel/vbmeta.img\" --partition_size \"65536\" --partition_name \"vbmeta\" --hash_algorithm \"sha256\" --algorithm \"SHA256_RSA4096\" --key \"$SRC_DIR/security/avb/testkey_rsa4096.pem\"" || return 1
fi

LOG "- Installing KernelSU Next manager to preload..."
KERNELSU_MANAGER_APK="https://github.com/GoRhanHee/android_kernel_samsung_sm8550_common/releases/download/5.15.206/KernelSU_Next_v3.2.0-21-g5a4a7187_33150-release.apk"
APK_PATH="system/preload/KernelSU-Next/com.rifsxd.ksunext-mesa==/base.apk"
mkdir -p "$WORK_DIR/system/$(dirname "$APK_PATH")"
curl -L -s -o "$WORK_DIR/system/$APK_PATH" -z "$WORK_DIR/system/$APK_PATH" "$KERNELSU_MANAGER_APK"

sed -i "/system\\/preload/d" "$WORK_DIR/configs/fs_config-system" \
    && sed -i "/system\\/preload/d" "$WORK_DIR/configs/file_context-system"
while read -r i; do
    FILE="$(echo -n "$i"| sed "s.$WORK_DIR/system/..")"
    [ -d "$i" ] && echo "$FILE 0 0 755 capabilities=0x0" >> "$WORK_DIR/configs/fs_config-system"
    [ -f "$i" ] && echo "$FILE 0 0 644 capabilities=0x0" >> "$WORK_DIR/configs/fs_config-system"
    FILE="$(echo -n "$FILE" | sed 's/\\./\\\\./g')"
    echo "/$FILE u:object_r:system_file:s0" >> "$WORK_DIR/configs/file_context-system"
done <<< "$(find "$WORK_DIR/system/system/preload")"

rm -f "$WORK_DIR/system/system/etc/vpl_apks_count_list.txt"
while read -r i; do
    FILE="$(echo "$i" | sed "s.$WORK_DIR/system..")"
    echo "$FILE" >> "$WORK_DIR/system/system/etc/vpl_apks_count_list.txt"
done <<< "$(find "$WORK_DIR/system/system/preload" -name "*.apk" | sort)"

unset ASTRAL_KERNEL_DIR KERNELSU_MANAGER_APK APK_PATH

LOG_STEP_OUT