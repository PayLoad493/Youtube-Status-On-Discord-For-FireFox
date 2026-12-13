// Passes the song from the page to the extension.
window.addEventListener("message", e => {
    if (e.source === window && e.data?.ytmStatus) chrome.runtime.sendMessage({ track: e.data.track });
});
