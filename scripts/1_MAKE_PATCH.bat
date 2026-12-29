@echo off
setlocal
cd /d "%~dp0"
title RMX3938 step 1 - MAKE PATCH

if not exist backup\splloader.bin goto needbackup
if not exist backup\uboot.bin goto needbackup

if exist spl-unlock.bin goto already

echo Copying own backup to working files...
copy /Y backup\splloader.bin splloader.bin >nul
copy /Y backup\uboot.bin uboot.bin >nul

echo [1/2] gen_spl-unlock.exe splloader.bin
gen_spl-unlock.exe splloader.bin
if errorlevel 1 goto fail
if not exist spl-unlock.bin goto fail

echo [2/2] chsize.exe uboot.bin
chsize.exe uboot.bin
if errorlevel 1 goto fail

ren splloader.bin u-boot-spl-16k-emmc-sign.bin
if errorlevel 1 goto fail
ren uboot.bin uboot_bak.bin
if errorlevel 1 goto fail

copy /Y spl-unlock.bin backup\spl-unlock.bin >nul

:already
echo.
powershell -NoProfile -ExecutionPolicy Bypass -Command "$u=(Get-FileHash 'spl-unlock.bin' -Algorithm SHA256).Hash; $s=(Get-FileHash 'u-boot-spl-16k-emmc-sign.bin' -Algorithm SHA256).Hash; Write-Host ('spl-unlock.bin               : ' + $u); Write-Host ('u-boot-spl-16k-emmc-sign.bin : ' + $s); if ($u -eq $s) { Write-Host 'RESULT: SPL WAS NOT PATCHED (patterns not found). STOP! Do not run 2_UNLOCK.bat.' -ForegroundColor Red } elseif ($u -eq 'E1885EED99B7C483478FC4973475A1805935B8D98E86CA4628A28C7BFE91CF60') { Write-Host 'RESULT: OK - SPL patched, matches the verified RMX3938 F.25 image (80 bytes NOPed).' -ForegroundColor Green } else { Write-Host 'RESULT: SPL patched, but differs from the expected RMX3938 F.25 image. Usually OK, but untested.' -ForegroundColor Yellow }"
echo.
pause
exit /b 0

:needbackup
echo Run 0_BACKUP.bat first.
pause
exit /b 1
:fail
echo.
echo PATCH FAILED - see message above. Do not continue.
pause
exit /b 1
