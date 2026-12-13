// Runs inside the YouTube Music page and reads the current song.
let lastKey = "";
let lastSent = 0;

function read() {
    const video = document.querySelector("video");
    const meta = navigator.mediaSession.metadata;
    const player = document.querySelector("#movie_player");
    if (!video || !meta || video.paused || player?.classList.contains("ad-showing")) return null;

    // Ask YouTube's player for the time: it counts within the current song,
    // while the video element can keep counting from one song into the next
    const videoId = player?.getVideoData?.().video_id ?? new URLSearchParams(location.search).get("v");
    return {
        title: meta.title,
        artist: meta.artist,
        album: meta.album,
        artwork: meta.artwork.at(-1)?.src,
        url: videoId ? `https://music.youtube.com/watch?v=${videoId}` : "",
        position: player?.getCurrentTime?.() ?? video.currentTime,
        duration: player?.getDuration?.() ?? video.duration
    };
}

function check() {
    const track = read();
    // changes on a new song, a seek or a replay
    const key = track
        ? `${track.title}|${track.artist}|${Math.round(track.duration)}|${Math.round((Date.now() / 1000 - track.position) / 5)}`
        : "";

    // an idle tab stays quiet, so it can't overwrite another tab that is playing
    if (!key && !lastKey) return;
    // unchanged: only remind Discord now and then that the tab is still open
    if (key === lastKey && Date.now() - lastSent < 10000) return;
    lastKey = key;
    lastSent = Date.now();

    window.postMessage({ ytmStatus: true, track }, location.origin);
}

document.addEventListener("pause", check, true);
setInterval(check, 2000);
