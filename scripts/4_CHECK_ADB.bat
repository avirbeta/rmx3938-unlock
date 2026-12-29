@echo off
setlocal
set ADB=C:\platform-tools\adb.exe
if not exist "%ADB%" set ADB=adb
echo Checking bootloader state through ADB...
echo.
for /f "usebackq delims=" %%i in (`"%ADB%" shell getprop ro.boot.flash.locked`) do echo   ro.boot.flash.locked          = %%i
for /f "usebackq delims=" %%i in (`"%ADB%" shell getprop ro.boot.vbmeta.device_state`) do echo   ro.boot.vbmeta.device_state   = %%i
for /f "usebackq delims=" %%i in (`"%ADB%" shell getprop ro.boot.verifiedbootstate`) do echo   ro.boot.verifiedbootstate     = %%i
for /f "usebackq delims=" %%i in (`"%ADB%" shell getprop ro.boot.veritymode`) do echo   ro.boot.veritymode            = %%i
echo.
echo Expected after a successful unlock:
echo   ro.boot.flash.locked = 0
echo   ro.boot.vbmeta.device_state = unlocked
echo   ro.boot.verifiedbootstate = orange
echo.
pause
