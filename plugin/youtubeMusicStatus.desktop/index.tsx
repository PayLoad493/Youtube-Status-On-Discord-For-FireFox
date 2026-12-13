/*
 * Shows what you play on music.youtube.com as your Discord activity.
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import definePlugin, { PluginNative } from "@utils/types";
import { Activity } from "@vencord/discord-types";
import { ActivityFlags, ActivityStatusDisplayType, ActivityType } from "@vencord/discord-types/enums";
import { ApplicationAssetUtils, FluxDispatcher } from "@webpack/common";

const Native = VencordNative.pluginHelpers.YouTubeMusicStatus as PluginNative<typeof import("./native")>;

// The app ID Vencord's own MusicRichPresence plugin uses, needed for album art
const APP_ID = "1108588077900898414";

let interval: ReturnType<typeof setInterval> | undefined;
let lastSong = "";
let lastStart = 0;
let running = false;

function setActivity(activity: Activity | null) {
    FluxDispatcher.dispatch({
        type: "LOCAL_ACTIVITY_UPDATE",
        activity,
        socketId: "YouTubeMusicStatus"
    });
}

async function update() {
    const track = await Native.getTrack();
    if (!running) return;

    const song = track ? `${track.title}|${track.artist}` : "";
    const start = track ? Date.now() - track.position * 1000 : 0;
    // only send an update when the song changes or you seek
    if (song === lastSong && Math.abs(start - lastStart) < 5000) return;

    const [image] = track?.artwork
        ? await ApplicationAssetUtils.fetchAssetIds(APP_ID, [track.artwork])
        : [undefined];
    if (!running) return;
    lastSong = song;
    lastStart = start;

    setActivity(track && {
        application_id: APP_ID,
        name: "YouTube Music",
        type: ActivityType.LISTENING,
        status_display_type: ActivityStatusDisplayType.STATE,
        details: track.title,
        state: track.artist || undefined,
        details_url: track.url || undefined,
        assets: image ? { large_image: image, large_text: track.album || undefined } : undefined,
        timestamps: track.duration ? { start, end: start + track.duration * 1000 } : undefined,
        flags: ActivityFlags.INSTANCE
    });
}

export default definePlugin({
    name: "YouTubeMusicStatus",
    description: "Shows your YouTube Music song as your Discord activity",
    authors: [{ name: "me", id: 0n }],

    async start() {
        running = true;
        await Native.startServer();
        clearInterval(interval);
        if (running) interval = setInterval(update, 3000);
    },

    stop() {
        running = false;
        clearInterval(interval);
        lastSong = "";
        lastStart = 0;
        setActivity(null);
        Native.stopServer();
    }
});
