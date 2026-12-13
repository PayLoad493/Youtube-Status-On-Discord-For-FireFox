/*
 * Listens on 127.0.0.1 only, for the track sent by the browser helper.
 * Nothing here connects out to the internet.
 */

import type { IpcMainInvokeEvent } from "electron";
import { createServer, type Server } from "http";

const PORT = 6473;
// the helper reports every 10s; much older than this means the tab was closed
const STALE_MS = 25_000;

export interface Track {
    title: string;
    artist: string;
    album: string;
    artwork: string;
    url: string;
    position: number;
    duration: number;
}

let server: Server | null = null;
let track: Track | null = null;
let receivedAt = 0;
let wanted = false;

function text(value: unknown) {
    return typeof value === "string" ? value.slice(0, 256) : "";
}

function parse(body: string): Track | null {
    const data = JSON.parse(body);
    if (!data || !text(data.title)) return null;

    return {
        title: text(data.title),
        artist: text(data.artist),
        album: text(data.album),
        artwork: text(data.artwork),
        url: text(data.url),
        position: Number(data.position) || 0,
        duration: Number(data.duration) || 0
    };
}

function current() {
    if (!track) return null;

    const age = Date.now() - receivedAt;
    // the position was measured when it arrived, so add the time since then
    return age < STALE_MS ? { ...track, position: track.position + age / 1000 } : null;
}

// only regular Discord shows the song, so Canary must never take the port
const isCanary = /canary/i.test(process.execPath);

export function startServer(_?: IpcMainInvokeEvent) {
    if (isCanary) return;
    wanted = true;
    if (server) return;

    server = createServer((req, res) => {
        // lets a second Discord (e.g. Canary) read the song. Websites cannot read
        // this reply, and the Host check blocks DNS rebinding tricks
        if (req.method === "GET" && req.url === "/track" && !req.headers.origin && req.headers.host === `127.0.0.1:${PORT}`) {
            res.writeHead(200, { "Content-Type": "application/json" }).end(JSON.stringify(current()));
            return;
        }

        // Websites cannot fake this header, so they can't send fake songs
        const fromExtension = /^(moz|chrome)-extension:\/\//.test(req.headers.origin ?? "");
        if (!fromExtension || req.method !== "POST" || req.url !== "/track") {
            res.writeHead(403).end();
            return;
        }

        let body = "";
        req.on("data", chunk => {
            body += chunk;
            if (body.length > 10_000) req.destroy();
        });
        req.on("end", () => {
            try {
                track = parse(body);
                receivedAt = Date.now();
                res.writeHead(204).end();
            } catch {
                res.writeHead(400).end();
            }
        });
    });

    // usually means another Discord has the port; getTrack handles that
    server.on("error", () => { server = null; });
    server.listen(PORT, "127.0.0.1");
}

export function stopServer(_?: IpcMainInvokeEvent) {
    wanted = false;
    server?.close();
    server = null;
    track = null;
}

export async function getTrack(_?: IpcMainInvokeEvent): Promise<Track | null> {
    if (isCanary) return null;
    if (server) return current();

    // another Discord has the port: ask it, or take over if it has closed
    try {
        const res = await fetch(`http://127.0.0.1:${PORT}/track`);
        return res.ok ? await res.json() : null;
    } catch {
        if (wanted) startServer();
        return null;
    }
}
