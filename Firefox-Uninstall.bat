@echo off
setlocal
title YouTube Music helper - remove from Firefox

rem Optional: Firefox-Uninstall.bat "D:\path\to\Firefox"
set "FF=%~1"
if not defined FF set "FF=%ProgramFiles%\Mozilla Firefox"
if not exist "%FF%\firefox.exe" if "%~1"=="" set "FF=%ProgramFiles(x86)%\Mozilla Firefox"
if not exist "%FF%\firefox.exe" goto nofirefox

(type nul > "%FF%\ytm-write-test") 2>nul
if not exist "%FF%\ytm-write-test" goto elevate
del "%FF%\ytm-write-test"

rem Only remove autoconfig.js if it is the one this package added
findstr /l /c:"ytm.cfg" "%FF%\defaults\pref\autoconfig.js" >nul 2>&1 && del "%FF%\defaults\pref\autoconfig.js"
if exist "%FF%\ytm.cfg" del "%FF%\ytm.cfg"
if exist "%FF%\ytm-helper" rmdir /s /q "%FF%\ytm-helper"
echo Removed. Restart Firefox.
goto end

:elevate
if "%~2"=="elevated" goto failed
echo Asking Windows for administrator permission...
set "SELF=%~f0"
powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe -Verb RunAs -ArgumentList ('/c ' + $q + $q + $env:SELF + $q + ' ' + $q + $env:FF + $q + ' elevated' + $q)"
goto end

:nofirefox
echo Firefox was not found.
goto end

:failed
echo Could not write to the Firefox folder.

:end
echo.
pause
