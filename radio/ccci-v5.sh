#!/system/bin/sh
# Run only inside a private mount namespace on a K01 eng build.
set -eu
cd /data/local/tmp/k01-radio
test "$(getprop ro.product.device)" = k01
test "$(id -u)" = 0
test "$(readlink /proc/self/ns/mnt)" != "$(readlink /proc/1/ns/mnt)"
test "$(cat /sys/kernel/ccci/md1_postfix)" = 1_lwg_n
test "$(cat /sys/kernel/ccci/version)" = 6
case "$1" in
    ccci_fsd|ccci_mdinit) ;;
    *) exit 2 ;;
esac
if pidof "$1" >/dev/null; then exit 1; fi
mount -o rprivate none /
echo 5 >"version.$1"
mount -o bind "version.$1" /sys/kernel/ccci/version
export LD_LIBRARY_PATH=$PWD/lib
exec "./bin/$1" 0
