@echo off
setlocal
title YouTube Music helper - Firefox setup

rem Optional: Firefox-Setup.bat "D:\path\to\Firefox"
set "FF=%~1"
if not defined FF set "FF=%ProgramFiles%\Mozilla Firefox"
if not exist "%FF%\firefox.exe" if "%~1"=="" set "FF=%ProgramFiles(x86)%\Mozilla Firefox"
if not exist "%FF%\firefox.exe" goto nofirefox
set "SRC=%~dp0firefox"
if not exist "%SRC%\ytm-helper\manifest.json" goto nofiles
if "%~2"=="elevated" goto checkaccess

echo This adds the YouTube Music helper to Firefox and loads it on every start.
echo Firefox folder: %FF%
echo.
echo READ THIS FIRST:
echo  - The helper is not signed by Mozilla.
echo  - To load it, this turns off Firefox's lockdown for startup scripts.
echo    Those scripts get full control of the browser.
echo  - Firefox-Uninstall.bat undoes it.
echo.
choice /c YN /m "Continue"
if errorlevel 2 goto end

:checkaccess
(type nul > "%FF%\ytm-write-test") 2>nul
if not exist "%FF%\ytm-write-test" goto elevate
del "%FF%\ytm-write-test"

rem Stop if something else already uses Firefox startup scripts
findstr /l /c:"general.config.filename" "%FF%\defaults\pref\*.js" 2>nul | findstr /v /l /c:"ytm.cfg" >nul && goto conflict

if not exist "%FF%\ytm-helper" mkdir "%FF%\ytm-helper"
if not exist "%FF%\defaults\pref" mkdir "%FF%\defaults\pref"
copy /y "%SRC%\ytm-helper\*" "%FF%\ytm-helper\" >nul || goto failed
copy /y "%SRC%\ytm.cfg" "%FF%\ytm.cfg" >nul || goto failed
copy /y "%SRC%\autoconfig.js" "%FF%\defaults\pref\autoconfig.js" >nul || goto failed
echo.
echo Done. Close Firefox completely (menu, then Exit) and open it again.
goto end

:elevate
if "%~2"=="elevated" goto failed
echo Asking Windows for administrator permission...
set "SELF=%~f0"
powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe -Verb RunAs -ArgumentList ('/c ' + $q + $q + $env:SELF + $q + ' ' + $q + $env:FF + $q + ' elevated' + $q)"
goto end

:nofirefox
echo Firefox was not found. The Microsoft Store version is not supported.
echo If Firefox is somewhere else, run: Firefox-Setup.bat "C:\path\to\Firefox"
goto end

:nofiles
echo The "firefox" folder is missing. Unzip the whole package first.
goto end

:conflict
echo Firefox already has a different startup script, so nothing was changed.
goto end

:failed
echo Something went wrong. Setup did not finish.

:end
echo.
pause
