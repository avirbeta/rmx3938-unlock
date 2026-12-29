@echo off
setlocal
cd /d "%~dp0"
title RMX3938 step 2 - UNLOCK

if not exist spl-unlock.bin goto missing
if not exist u-boot-spl-16k-emmc-sign.bin goto missing
if not exist uboot_bak.bin goto missing

echo ================================================================
echo  STEP 2/4 - erase SPL (splloader + splloader_bak)
echo ================================================================
echo.
echo  Put the phone into BROM/download mode:
echo    unplug USB  -  hold VOL DOWN  -  plug USB into PC.
echo  spd_dump is waiting up to 300 s...
echo.
spd_dump.exe --wait 300 exec_addr 0x65015f08 fdl fdl1-dl.bin 0x65000800 fdl lk-fdl2-sign.bin 0x9efffe00 exec e splloader e splloader_bak reset
if errorlevel 1 goto fail

echo.
echo  STEP 3/4 - writing fdl2-cboot.bin to uboot_a and uboot_b ...
echo  The phone resets after this. Wait for spd_dump to finish.
echo.
spd_dump.exe --wait 300 exec_addr 0x65015f08 fdl fdl1-dl.bin 0x65000800 fdl lk-fdl2-sign.bin 0x9efffe00 exec rawdata 1 timeout 60000 blk_size 4096 w uboot_a fdl2-cboot.bin w uboot_b fdl2-cboot.bin reset
if errorlevel 1 goto fail

echo.
echo  STEP 4a - POWER CYCLE now:
echo    1. Unplug USB.
echo    2. Hold POWER 10-15 s.
echo    3. Hold VOL DOWN and plug USB into PC.
echo    4. Press any key here: spd_dump will run spl-unlock.bin via CVE-2022-38694.
echo.
pause
spd_dump.exe --wait 120 exec_addr 0x65015f08 fdl spl-unlock.bin 0x65000800
echo.
echo  NOTE: "EXEC FDL1", "CHECK_BAUD FAIL" and "device removed" are EXPECTED here
echo  (the patched SPL executes and reboots the phone).
echo.
echo  STEP 4b - POWER CYCLE again (unplug USB, hold POWER 10-15 s, hold VOL DOWN, plug USB),
echo  then press any key to read and check miscdata (unlock data).
echo.
pause
spd_dump.exe --wait 300 exec_addr 0x65015f08 fdl fdl1-dl.bin 0x65000800 fdl lk-fdl2-sign.bin 0x9efffe00 exec verbose 2 read_part miscdata 8192 64 m.bin reset
if errorlevel 1 goto fail

if exist m.bin copy /Y m.bin backup\m_after_unlock.bin >nul
powershell -NoProfile -ExecutionPolicy Bypass -Command "$b=[IO.File]::ReadAllBytes('m.bin'); $nz=($b | Where-Object { $_ -ne 0 } | Measure-Object).Count; Write-Host ''; if ($nz -eq 0) { Write-Host 'm.bin = ALL ZERO -> unlock data NOT written (still locked).' -ForegroundColor Red; Write-Host 'Do NOT panic: run 3_RESTORE.bat, the phone must stay bootable.' -ForegroundColor Red } else { Write-Host ('m.bin is NOT zero (' + $nz + ' non-zero bytes) -> unlock data written. UNLOCKED.') -ForegroundColor Green; Write-Host 'Run 3_RESTORE.bat to put stock SPL + lk back.' -ForegroundColor Green }; (Format-Hex m.bin | Out-String)"
echo.
pause
exit /b 0

:missing
echo Missing prepared files. Run 0_BACKUP.bat, then 1_MAKE_PATCH.bat first.
pause
exit /b 1
:fail
echo.
echo Command FAILED. Do NOT panic: re-enter BROM (VOL DOWN + USB) and run 3_RESTORE.bat.
pause
exit /b 1
