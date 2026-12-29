@echo off
setlocal
cd /d "%~dp0"
title RMX3938 step 0 - BACKUP

echo ================================================================
echo  realme Note 60x RMX3938 (ums9230, eMMC) - STEP 0: BACKUP
echo ================================================================
echo.
echo  Put the phone into BROM/download mode RIGHT NOW:
echo    1. Unplug USB. Power the phone OFF (hold POWER 10-15 s if needed).
echo    2. Hold VOL DOWN and plug USB into the PC.
echo       If no connection: try POWER+VOL DOWN or POWER+VOL UP+VOL DOWN while plugging.
echo    3. FIRST TIME ONLY - install the libusb driver for this device:
echo       run Zadig as Administrator, enable Options - List All Devices,
echo       select "SPRD U2S Diag" / "SPRD Gadget Serial" with USB ID 1782 4D00,
echo       target driver = libusbK, click Replace Driver.
echo       (spd_dump.exe here is the x64 libusb build, it does NOT use a COM port.)
echo.
echo  spd_dump is waiting up to 300 s for the phone...
echo.

spd_dump.exe --wait 300 exec_addr 0x65015f08 fdl fdl1-dl.bin 0x65000800 fdl lk-fdl2-sign.bin 0x9efffe00 exec r splloader r uboot r misc r miscdata reset
if errorlevel 1 goto fail
if not exist splloader if not exist splloader.bin goto fail
if not exist uboot if not exist uboot.bin goto fail

if not exist backup mkdir backup
if exist splloader.bin copy /Y splloader.bin backup\splloader.bin >nul
if exist splloader copy /Y splloader backup\splloader.bin >nul
if exist uboot.bin copy /Y uboot.bin backup\uboot.bin >nul
if exist uboot copy /Y uboot backup\uboot.bin >nul
if exist misc.bin copy /Y misc.bin backup\misc.bin >nul
if exist misc copy /Y misc backup\misc.bin >nul
if exist miscdata.bin copy /Y miscdata.bin backup\miscdata.bin >nul
if exist miscdata copy /Y miscdata backup\miscdata.bin >nul

echo.
echo BACKUP OK. Files saved to backup\ :
dir /b backup
echo.
echo The phone was reset by spd_dump (reboot or staying in BROM is normal).
echo NEXT: run 1_MAKE_PATCH.bat
pause
exit /b 0

:fail
echo.
echo BACKUP FAILED. Do NOT continue.
echo Check the SPRD driver and the key combination, then re-run 0_BACKUP.bat.
pause
exit /b 1

