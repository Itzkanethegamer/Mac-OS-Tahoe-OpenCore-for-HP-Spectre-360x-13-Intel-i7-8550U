@echo off
title Setup - download macOS and make your SMBIOS
cd /d "%~dp0"
:menu
cls
echo ============================================================
echo   HP Spectre x360 13-ae0xx - OpenCore setup
echo ============================================================
echo.
echo   1.  Download macOS from Apple   (about 900 MB)
echo   2.  Generate your own SMBIOS    (REQUIRED before booting)
echo   3.  Do both
echo   4.  Exit
echo.
set "C="
set /p C=Choose 1-4: 
if "%C%"=="1" goto macos
if "%C%"=="2" goto smbios
if "%C%"=="3" goto both
goto :eof

:both
call :macos_do
call :smbios_do
goto done

:macos
call :macos_do
goto done

:smbios
call :smbios_do
goto done

:macos_do
echo.
echo --- Downloading macOS from Apple ---
call :needpy || exit /b
if not exist "macrecovery.py" (
  powershell -NoProfile -Command "Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/acidanthera/OpenCorePkg/master/Utilities/macrecovery/macrecovery.py' -OutFile 'macrecovery.py'"
)
if not exist "macrecovery.py" ( echo [!!] Could not download macrecovery.py & pause & exit /b )
echo Fetching the recovery image (this takes a while)...
python macrecovery.py -b Mac-937A206F2EE63C01 -m 00000000000000000 download -o com.apple.recovery.boot
if exist "com.apple.recovery.boot\BaseSystem.dmg" (
  echo [OK] macOS downloaded to com.apple.recovery.boot
) else (
  echo [!!] Download failed - check your internet and try again.
)
exit /b

:smbios_do
echo.
echo --- Generating your SMBIOS ---
call :needpy || exit /b
if not exist "GenSMBIOS\GenSMBIOS.bat" (
  echo Downloading GenSMBIOS...
  powershell -NoProfile -Command "Invoke-WebRequest -Uri 'https://github.com/corpnewt/GenSMBIOS/archive/refs/heads/master.zip' -OutFile '%TEMP%\gs.zip'; Expand-Archive -Force '%TEMP%\gs.zip' '%TEMP%\gsx'; Move-Item -Force '%TEMP%\gsx\GenSMBIOS-master' 'GenSMBIOS'"
)
if not exist "GenSMBIOS\GenSMBIOS.bat" ( echo [!!] Could not download GenSMBIOS & pause & exit /b )
echo.
echo ------------------------------------------------------------
echo   IN GENSMBIOS, DO THIS:
echo     1. Press  1  + Enter      (install MacSerial)
echo     2. Press  2  + Enter      (select config.plist)
echo        then DRAG  EFI\OC\config.plist  onto the window + Enter
echo     3. Press  3  + Enter      (generate)
echo        type  MacBookPro16,2  + Enter
echo   It writes the Serial / MLB / UUID straight into config.plist.
echo   Afterwards set ROM yourself in ProperTree (any 6-byte hex).
echo ------------------------------------------------------------
echo.
pause
call "GenSMBIOS\GenSMBIOS.bat"
exit /b

:needpy
where python >nul 2>&1 && exit /b 0
echo [!!] Python is not installed. Get it from python.org and
echo      tick "Add Python to PATH", then run this again.
pause
start "" "https://www.python.org/downloads/"
exit /b 1

:done
echo.
echo Done. Next: copy the EFI folder and com.apple.recovery.boot
echo to a FAT32/GPT USB stick, set Secure Boot OFF, reboot, tap F9.
echo.
pause
goto menu
