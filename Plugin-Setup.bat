@echo off
setlocal
title YouTube Music status - plugin setup

rem Optional: Plugin-Setup.bat "D:\path\to\Vencord"
set "DIR=%~1"
if not defined DIR set "DIR=%USERPROFILE%\Vencord"
set "SRC=%~dp0plugin\youtubeMusicStatus.desktop"
set "DEST=%DIR%\src\userplugins\youtubeMusicStatus.desktop"
set "RAW=https://raw.githubusercontent.com/PayLoad493/Youtube-Status-On-Discord-For-FireFox/main/plugin/youtubeMusicStatus.desktop"
set "CURL=%SystemRoot%\System32\curl.exe"
set "TAR=%SystemRoot%\System32\tar.exe"
set "TMPDIR=%TEMP%\ytm-status-%RANDOM%%RANDOM%"

echo This adds the YouTubeMusicStatus plugin to Vencord.
echo Vencord folder: %DIR%
echo.
echo  - Vencord is against Discord's terms of service.
echo  - It downloads anything missing (Vencord, pnpm, the plugin).
echo  - It asks again before closing Discord.
echo.
choice /c YN /m "Continue"
if errorlevel 2 goto end

where node >nul 2>&1 || goto nonode
node -e "process.exit(Number(process.versions.node.split('.')[0]) >= 22 ? 0 : 1)" || goto nonode
mkdir "%TMPDIR%" || goto failed

rem This file was run on its own: get the plugin from GitHub
if exist "%SRC%\index.tsx" goto havesrc
echo Downloading the plugin...
set "SRC=%TMPDIR%\plugin"
mkdir "%TMPDIR%\plugin" || goto failed
"%CURL%" -fsSL -o "%TMPDIR%\plugin\index.tsx" "%RAW%/index.tsx" || goto failed
"%CURL%" -fsSL -o "%TMPDIR%\plugin\native.ts" "%RAW%/native.ts" || goto failed

:havesrc
where pnpm >nul 2>&1 && goto havepnpm
echo Installing pnpm...
call npm install -g --allow-scripts=pnpm pnpm || goto failed
where pnpm >nul 2>&1 || goto reopen

:havepnpm
if exist "%DIR%\package.json" goto copy
echo Downloading Vencord...
"%CURL%" -fsSL -o "%TMPDIR%\vencord.zip" "https://github.com/Vendicated/Vencord/archive/refs/heads/main.zip" || goto failed
if not exist "%DIR%" mkdir "%DIR%" || goto failed
"%TAR%" -xf "%TMPDIR%\vencord.zip" -C "%DIR%" --strip-components=1 || goto failed

:copy
echo Adding the plugin...
if not exist "%DEST%" mkdir "%DEST%" || goto failed
copy /y "%SRC%\*" "%DEST%\" >nul || goto failed

echo Building, this can take a minute...
cd /d "%DIR%" || goto failed
call pnpm install --frozen-lockfile || goto failed

rem Vencord's build asks Git for a version. Without Git, give it one by hand
set "FLAGS="
where git >nul 2>&1 || goto nogit
if exist "%DIR%\.git" goto build
:nogit
set "VENCORD_HASH=nogit"
set "VENCORD_REMOTE=Vendicated/Vencord"
set "FLAGS=--disable-updater"
:build
call pnpm build %FLAGS% || goto failed

echo.
echo Built. The last step patches Discord. It closes Discord and ends any call.
choice /c YN /m "Patch Discord now"
if errorlevel 2 goto later
taskkill /f /im Discord.exe >nul 2>&1
call pnpm inject -branch stable || goto failed
echo.
echo Done. Open Discord, go to Settings, then Plugins,
echo and turn on YouTubeMusicStatus.
goto end

:later
echo Discord was not changed. Run this again when you're ready.
goto end

:nonode
echo Node.js 22 or newer is needed.
where winget >nul 2>&1 || goto manual
choice /c YN /m "Install Node.js now"
if errorlevel 2 goto manual
winget install -e --id OpenJS.NodeJS.LTS || goto failed
echo Installed. Close this window and run this file again.
goto end

:manual
echo Get Node.js from https://nodejs.org then run this file again.
goto end

:reopen
echo pnpm was installed. Close this window and run this file again.
goto end

:failed
echo.
echo Something went wrong. Read the message above.

:end
echo.
pause
