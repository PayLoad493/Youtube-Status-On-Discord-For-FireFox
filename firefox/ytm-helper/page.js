// Runs inside the YouTube Music page and reads the current song.
let wasPlaying = false;
let pending;

function report() {
    const video = document.querySelector("video");
    const meta = navigator.mediaSession.metadata;
    const isAd = document.querySelector("#movie_player.ad-showing");
    const playing = Boolean(video && meta && !video.paused && !isAd);

    // an idle tab stays quiet, so it can't overwrite another tab that is playing
    if (!playing && !wasPlaying) return;
    wasPlaying = playing;

    const videoId = new URLSearchParams(location.search).get("v");
    const track = playing ? {
        title: meta.title,
        artist: meta.artist,
        album: meta.album,
        artwork: meta.artwork.at(-1)?.src,
        url: videoId ? `https://music.youtube.com/watch?v=${videoId}` : "",
        position: video.currentTime,
        duration: video.duration
    } : null;

    window.postMessage({ ytmStatus: true, track }, location.origin);
}

// report when something changes, waiting a moment for the song details to load
for (const type of ["playing", "pause", "seeked", "loadedmetadata"]) {
    document.addEventListener(type, () => {
        clearTimeout(pending);
        pending = setTimeout(report, type === "pause" ? 0 : 1000);
    }, true);
}

// and now and then, so Discord knows the tab is still open
setInterval(report, 10000);
