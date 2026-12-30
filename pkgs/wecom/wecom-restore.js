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
    }
}

workspace.windowList().forEach(watchWeCom);
workspace.windowAdded.connect(watchWeCom);
