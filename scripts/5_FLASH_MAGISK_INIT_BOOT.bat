@echo off
setlocal
cd /d "%~dp0"
title RMX3938 - flash Magisk-patched init_boot_b via BROM

if not exist magisk_patched_init_boot_b.img goto missing

echo ================================================================
echo  Flash Magisk-patched init_boot_b.img (8 MB) via BROM
echo ================================================================
echo.
echo  Put the phone into BROM/download mode:
echo    unplug USB  -  hold VOL DOWN  -  plug USB into PC  -  keep 10-15 s.
echo  spd_dump is waiting up to 300 s...
echo.
spd_dump.exe --wait 300 exec_addr 0x65015f08 fdl fdl1-dl.bin 0x65000800 fdl lk-fdl2-sign.bin 0x9efffe00 exec rawdata 1 timeout 60000 blk_size 4096 w_force init_boot_b magisk_patched_init_boot_b.img reset
if errorlevel 1 goto fail
echo.
echo Patched init_boot_b written. Phone should boot into Android with Magisk.
echo Check: adb shell "su -v"  (expected: 31.1:MAGISKSU)
pause
exit /b 0

:missing
echo magisk_patched_init_boot_b.img not found in this folder.
echo Patch your dumped init_boot_b.img in Magisk app first (see docs/MAGISK.md).
pause
exit /b 1
:fail
echo.
echo Flashing FAILED. Re-enter BROM (VOL DOWN + USB) and run this script again.
echo To roll back: flash the stock backup\\init_boot_b.img to init_boot_b via BROM.
pause
exit /b 1
