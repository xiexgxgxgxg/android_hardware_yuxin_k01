# MD1 engineering test

The K01 MRA58K daemons use the v5 port table. With v6 they try to open
`(null)`. The test starts each daemon in a private mount namespace and
keeps the kernel and all other processes on v6. It needs an initialized
K01 nvdata partition and the matching LWG firmware. It does not replace
the Android radio HAL or run automatically at boot.

With the device in Android, select its ADB serial and run
`hardware/yuxin/k01/radio/start-md1.sh` from the source root.
The stock loader may wait 60 seconds for the NVRAM service. Verify MD1
reaches 4/0 (READY). Before running the GSM multiplexer, use
`adb shell sh < hardware/yuxin/k01/radio/query-md1.sh` to read the modem
revision and SIM state. The query leaves the original error mode intact.

With RF disabled the K01 initially reported CFUN 0, ESIMS 255 and SIM busy.
For the no-card test the modem was initialized with AT+ESIMS=1 and
AT+CFUN=1. The latter enables radio operation. The test returned ESIMS 0
and SIM not inserted. No physical slot or network registration has been
validated with a card. Rebooting stops the temporary daemons.
