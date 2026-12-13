@echo off
setlocal
title YouTube Music status - plugin setup

rem Optional: Plugin-Setup.bat "D:\path\to\Vencord"
set "DIR=%~1"
if not defined DIR set "DIR=%USERPROFILE%\Vencord"
set "SRC=%~dp0plugin\youtubeMusicStatus.desktop"
set "DEST=%DIR%\src\userplugins\youtubeMusicStatus.desktop"
if not exist "%SRC%\index.tsx" goto nofiles

echo This adds the YouTubeMusicStatus plugin to Vencord.
echo Vencord folder: %DIR%
echo.
echo  - Vencord is against Discord's terms of service.
echo  - It downloads Vencord and pnpm if you don't have them.
echo  - It asks again before closing Discord.
echo.
choice /c YN /m "Continue"
if errorlevel 2 goto end

where git >nul 2>&1 || goto nogit
where node >nul 2>&1 || goto nonode
node -e "process.exit(Number(process.versions.node.split('.')[0]) >= 22 ? 0 : 1)" || goto nonode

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

:nofiles
echo The "plugin" folder is missing. Unzip the whole package first.
goto end

:nogit
echo Git is not installed. Get it from https://git-scm.com then run this again.
goto end

:nonode
echo Node.js 22 or newer is needed. Get it from https://nodejs.org then run this again.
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
