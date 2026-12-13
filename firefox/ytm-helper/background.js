// The only network request: to your own computer.
chrome.runtime.onMessage.addListener(({ track }) => {
    fetch("http://127.0.0.1:6473/track", { method: "POST", body: JSON.stringify(track) })
        .catch(() => { }); // Discord is closed
});
