@echo off
setlocal
cd /d "%~dp0"
title RMX3938 step 3 - RESTORE

if not exist u-boot-spl-16k-emmc-sign.bin goto missing
if not exist uboot_bak.bin goto missing
if not exist misc-wipe.bin goto missing

echo ================================================================
echo  RESTORE stock SPL + stock lk (uboot_a and uboot_b) + wipe misc
echo ================================================================
echo.
echo  Put the phone into BROM/download mode:
echo    unplug USB  -  hold VOL DOWN  -  plug USB into PC.
echo  spd_dump is waiting up to 300 s...
echo.
spd_dump.exe --wait 300 exec_addr 0x65015f08 fdl fdl1-dl.bin 0x65000800 fdl lk-fdl2-sign.bin 0x9efffe00 exec w splloader u-boot-spl-16k-emmc-sign.bin w uboot_a uboot_bak.bin w uboot_b uboot_bak.bin w misc misc-wipe.bin reset
if errorlevel 1 goto fail
echo.
echo RESTORE sent. The phone should reboot by itself; if not, hold POWER 10-20 s.
echo Wait 1-3 minutes for the first boot, then run 4_CHECK_ADB.bat.
pause
exit /b 0

:missing
echo Missing restore files (u-boot-spl-16k-emmc-sign.bin / uboot_bak.bin / misc-wipe.bin).
echo Run 0_BACKUP.bat and 1_MAKE_PATCH.bat first. Do not flash random files.
pause
exit /b 1
:fail
echo.
echo RESTORE command FAILED. Re-enter BROM (VOL DOWN + USB) and run 3_RESTORE.bat again.
echo Do NOT unplug or power off in the middle of a write.
pause
exit /b 1
