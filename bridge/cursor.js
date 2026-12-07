var lastTime = 0;
var last = "";
function sendCursor() {
    var p = workspace.cursorPos;
    var pos = Math.round(p.x) + "," + Math.round(p.y);
    if (pos === last) return;
    var now = Date.now();
    if (now - lastTime < 17) return;
    lastTime = now;
    last = pos;
    callDBus("org.loweres.CrimsonCursor", "/Cursor", "org.loweres.CrimsonCursor", "SetPosition", pos);
}
workspace.cursorPosChanged.connect(sendCursor);
sendCursor();
