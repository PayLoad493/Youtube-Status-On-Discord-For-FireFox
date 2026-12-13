YouTube Music status for Discord (Vencord + Firefox, Windows)
==============================================================

Shows the song you play on music.youtube.com as "Listening to" on Discord.
You need BOTH parts below.

BEFORE YOU START
- Vencord is a Discord mod and is against Discord's terms of service.
- The Firefox helper is not signed by Mozilla. To load it automatically,
  setup turns off Firefox's lockdown for startup scripts, which gives those
  scripts full control of the browser. Only run it if you accept that, and
  read the files first. They are all plain text.
- The helper sends the song to your own PC only (127.0.0.1). Discord then
  receives it so it can show your activity.
- Needs Firefox 128 or newer (not the Microsoft Store version) and the
  regular Discord desktop app. Canary is ignored on purpose.

PART 1: FIREFOX
1. Unzip the whole folder.
2. Double-click Firefox-Setup.bat, press Y, and approve the Windows prompt.
3. Close Firefox completely (menu, then Exit) and open it again.

PART 2: DISCORD PLUGIN
Custom plugins need Vencord built from source, even if you already have it.

EASY WAY: install Node.js (22 or newer), then double-click
Plugin-Setup.bat. Git is not needed. Or do it by hand (needs Git):
Install Node.js (22 or newer) and Git first. Then in PowerShell:

    npm install -g pnpm
    git clone https://github.com/Vendicated/Vencord "$HOME\Vencord"

Copy the folder plugin\youtubeMusicStatus.desktop into
Vencord\src\userplugins  (create "userplugins" if it is missing).

Quit Discord from the icon near the clock, then:

    cd "$HOME\Vencord"
    pnpm install
    pnpm build
    pnpm inject

Open Discord, go to Settings > Plugins and turn on YouTubeMusicStatus.
Keep the Vencord folder: Discord loads from it.

Then refresh YouTube Music and play a song.

REMOVE
- Firefox: run Firefox-Uninstall.bat and restart Firefox.
- Discord: run the regular Vencord installer and choose Repair.
