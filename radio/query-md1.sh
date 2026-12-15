#!/system/bin/sh
# The raw AT channel must be idle. Run before starting the multiplexer.
set -eu
test "$(getprop ro.product.device)" = k01
test "$(getprop ro.build.type)" = eng
test -c /dev/ttyC0
test -z "$(pidof gsm0710muxd mtkrild)"
grep -q '^md1:4/0 ' /sys/kernel/ccci/boot
exec 3<>/dev/ttyC0
query() {
    printf '%s\r' "$1" >&3
    timeout 2 cat <&3 | tr -d '\r' | grep -E '^(OK$|ERROR$|\+CME ERROR:|\+ESIMS:|\+CPIN:|\+CFUN:|\+CMEE:|MOLY|\+CGMR:)' || true
}
query AT+CGMR
query 'AT+CFUN?'
mode=$(query 'AT+CMEE?' | sed -n 's/^+CMEE: \([012]\)$/\1/p')
case "$mode" in 0|1|2) ;; *) exit 1 ;; esac
trap 'query "AT+CMEE=$mode" >/dev/null' EXIT
query AT+CMEE=2
query 'AT+ESIMS?'
query 'AT+CPIN?'
