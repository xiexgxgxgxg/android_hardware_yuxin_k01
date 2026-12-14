#!/bin/bash
# Extract only the physical controls used on K01 from the stock keypad map.
set -euo pipefail
src=$(realpath "$1")
cd "$(dirname "$0")"
mkdir -p input
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
debugfs -R 'cat /usr/keylayout/mtk-kpd.kl' "$src" | awk '$1=="key" && $2 ~ /^(114|115|116|158|102|139|212)$/ { print $1, $2, $3 }' > "$tmp"
test "$(wc -l < "$tmp")" = 7
cp "$tmp" input/mtk-kpd.kl
