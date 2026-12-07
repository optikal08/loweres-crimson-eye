
var lastTime = 0;
var last = "";
var previous = null;

function checkDesktop() {
    var p = workspace.cursorPos;
    var windows = workspace.windowList();
    var desktop = false;
    var blocked = false;

    for (var i = 0; i < windows.length; i++) {
        var w = windows[i];

        if (w.minimized) continue;

        var g = w.frameGeometry;

        if (p.x < g.x || p.x >= g.x + g.width ||
            p.y < g.y || p.y >= g.y + g.height)
            continue;

        if (w.desktopWindow)
            desktop = true;
        else
            blocked = true;
    }

    var allowed = desktop && !blocked;

    if (allowed !== previous) {
        previous = allowed;
        callDBus("org.loweres.CrimsonCursor",
                 "/Cursor",
                 "org.loweres.CrimsonCursor",
                 "SetDesktop", allowed);
    }
}

function sendCursor() {
    checkDesktop();

    var p = workspace.cursorPos;
    var pos = Math.round(p.x) + "," + Math.round(p.y);
    var now = Date.now();

    if (pos === last || now - lastTime < 17)
        return;

    lastTime = now;
    last = pos;

    callDBus("org.loweres.CrimsonCursor",
             "/Cursor",
             "org.loweres.CrimsonCursor",
             "SetPosition", pos);
}

function watchWindow(w) {
    var signals = [
        "frameGeometryChanged",
        "minimizedChanged",
        "desktopsChanged",
        "hiddenChanged"
    ];

    for (var i = 0; i < signals.length; i++) {
        try {
            w[signals[i]].connect(checkDesktop);
        } catch (e) {}
    }
}

var windows = workspace.windowList();
for (var i = 0; i < windows.length; i++)
    watchWindow(windows[i]);

workspace.cursorPosChanged.connect(sendCursor);

try {
    workspace.windowAdded.connect(function(w) {
        watchWindow(w);
        checkDesktop();
    });
    workspace.windowRemoved.connect(checkDesktop);
    workspace.windowActivated.connect(checkDesktop);
    workspace.currentDesktopChanged.connect(checkDesktop);
} catch (e) {}

sendCursor();
