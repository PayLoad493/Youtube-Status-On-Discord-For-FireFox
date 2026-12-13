@echo off
setlocal
title YouTube Music status - plugin setup

rem Optional: Plugin-Setup.bat "D:\path\to\Vencord"
set "DIR=%~1"
if not defined DIR set "DIR=%USERPROFILE%\Vencord"
set "SRC=%~dp0plugin\youtubeMusicStatus.desktop"
set "DEST=%DIR%\src\userplugins\youtubeMusicStatus.desktop"
set "REPO=https://github.com/PayLoad493/Youtube-Status-On-Discord-For-FireFox"

echo This adds the YouTubeMusicStatus plugin to Vencord.
echo Vencord folder: %DIR%
echo.
echo  - Vencord is against Discord's terms of service.
echo  - It downloads anything missing (Vencord, pnpm, the plugin).
echo  - It asks again before closing Discord.
echo.
choice /c YN /m "Continue"
if errorlevel 2 goto end

where git >nul 2>&1 || goto nogit
where node >nul 2>&1 || goto nonode
node -e "process.exit(Number(process.versions.node.split('.')[0]) >= 22 ? 0 : 1)" || goto nonode

rem This file was run on its own: get the plugin from GitHub
if exist "%SRC%\index.tsx" goto havesrc
echo Downloading the plugin...
set "PKG=%TEMP%\ytm-status-%RANDOM%%RANDOM%"
git clone --depth 1 %REPO% "%PKG%" || goto failed
set "SRC=%PKG%\plugin\youtubeMusicStatus.desktop"

:havesrc
where pnpm >nul 2>&1 && goto havepnpm
echo Installing pnpm...
call npm install -g --allow-scripts=pnpm pnpm || goto failed
where pnpm >nul 2>&1 || goto reopen

:havepnpm
if exist "%DIR%\package.json" goto copy
echo Downloading Vencord...
git clone https://github.com/Vendicated/Vencord "%DIR%" || goto failed

:copy
echo Adding the plugin...
if not exist "%DEST%" mkdir "%DEST%" || goto failed
copy /y "%SRC%\*" "%DEST%\" >nul || goto failed

echo Building, this can take a minute...
cd /d "%DIR%" || goto failed
call pnpm install --frozen-lockfile || goto failed
call pnpm build || goto failed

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

:nogit
echo Git is not installed.
set "NEED=Git.Git"
goto getit

:nonode
echo Node.js 22 or newer is needed.
set "NEED=OpenJS.NodeJS.LTS"

:getit
where winget >nul 2>&1 || goto manual
choice /c YN /m "Install %NEED% now"
if errorlevel 2 goto manual
winget install -e --id %NEED% || goto failed
echo Installed. Close this window and run this file again.
goto end

:manual
echo Get Git from https://git-scm.com and Node.js from https://nodejs.org
echo Then run this file again.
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
