# K01 hardware integration

Check out at hardware/yuxin/k01. The keypad mapping comes from the Android 6.0 MRA58K system image. Run ./extract-input.sh /path/to/system.img to reproduce it. The FT6x36 mapping follows the 3.18.140 input driver. Light and memory tracking use Android 11 HIDL adapters with the stock modules in vendor/yuxin/k01.
