let notifyWatcherRequested = false;

function startNotifyWatcher() {
    if (notifyWatcherRequested) {
        return;
    }
    notifyWatcherRequested = true;
    callDBus("org.freedesktop.systemd1", "/org/freedesktop/systemd1",
             "org.freedesktop.systemd1.Manager", "StartUnit", "wecom-notify.service", "replace");
}

function watchWeCom(window) {
    if (window.resourceClass.toString() !== "wxwork.exe") {
        return;
    }

    startNotifyWatcher();

    if (!window.normalWindow) {
        return;
    }

    if (!window.captionNormal && !window.closeable &&
        window.minSize.width === 1 && window.minSize.height === 1 &&
        window.maxSize.width === 1 && window.maxSize.height === 1) {
        window.skipTaskbar = true;
        return;
    }

    let restoredAt = 0;
    let activated = false;

    window.activeChanged.connect(() => {
        if (window.active && restoredAt) {
            activated = true;
        }
    });
    window.minimizedChanged.connect(() => {
        if (!window.minimized) {
            restoredAt = Date.now();
            activated = false;
            return;
        }

        // Wine can immediately minimize the main window again after KWin activates it.
        const mainWindow = window.captionNormal === "企业微信" || window.captionNormal === "WeCom";
        const bounced = activated && Date.now() - restoredAt <= 50;
        restoredAt = 0;
        activated = false;

        if (mainWindow && bounced) {
            callDBus("org.freedesktop.systemd1", "/org/freedesktop/systemd1",
                     "org.freedesktop.systemd1.Manager", "StartUnit", "wecom-restore.service", "replace");
        }
    });
}

workspace.windowList().forEach(watchWeCom);
workspace.windowAdded.connect(watchWeCom);
