#!/bin/bash
# Run from the Lineage checkout with ANDROID_SERIAL set to the target.
set -euo pipefail
: "${ANDROID_SERIAL:?Select the K01 in ANDROID_SERIAL}"
src=vendor/yuxin/k01
test "$(adb shell getprop ro.product.device | tr -d '\r')" = k01
test "$(adb shell getprop ro.build.type | tr -d '\r')" = eng
test "$(adb shell id -u | tr -d '\r')" = 0
adb shell 'grep -q "^md1:1/0 " /sys/kernel/ccci/boot && test -d /nvdata/md/NVRAM && test -d /protect_f/md && test -d /protect_s/md && test -z "$(pidof ccci_mdinit ccci_fsd gsm0710muxd)"'
(cd "$src" && sha256sum -c --quiet SHA256SUMS)
for f in modem_1_lwg_n.img dsp_1_lwg_n.bin; do
    adb exec-out cat /system/etc/firmware/"$f" | cmp - "$src/proprietary/etc/firmware/$f"
done
dir=/data/local/tmp/k01-radio
adb shell "mkdir -p $dir/bin $dir/lib && chmod 700 $dir"
adb push "$(dirname "$0")/ccci-v5.sh" "$dir/"
for f in "$src"/proprietary/bin/ccci_{fsd,mdinit}; do adb push "$f" "$dir/bin/"; done
for lib in ccci_util nvram custom_nvram nvram_platform nvram_sec mtk_drvb aed mrdump fs_mgr; do
    adb push "$src/proprietary/lib/lib$lib.so" "$dir/lib/"
done
adb shell "chmod 755 $dir/bin/ccci_*"
for service in ccci_fsd ccci_mdinit; do
    adb shell "cd $dir || exit 1; nohup unshare -m sh ccci-v5.sh $service >$dir/$service.log 2>&1 </dev/null &"
    sleep 1
    adb shell "pidof $service"
done
for i in {1..100}; do
    if adb shell 'grep -q "^md1:4/0 " /sys/kernel/ccci/boot'; then
        adb shell 'cat /sys/kernel/ccci/boot; cat /sys/kernel/ccci/version'
        exit 0
    fi
    sleep 1
done
echo "MD1 did not enter READY" >&2
exit 1
