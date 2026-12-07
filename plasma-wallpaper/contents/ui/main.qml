import org.kde.plasma.workspace.dbus as CrimsonDBus
import QtQuick
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root

    readonly property int optBrightness: wallpaper.configuration.Brightness === undefined ? 100 : wallpaper.configuration.Brightness
    readonly property int optEyeSize: wallpaper.configuration.EyeSize === undefined ? 85 : wallpaper.configuration.EyeSize
    readonly property int optDensity: wallpaper.configuration.Density === undefined ? 180 : wallpaper.configuration.Density
    readonly property int optFps: wallpaper.configuration.Fps === undefined ? 60 : wallpaper.configuration.Fps
    readonly property bool optTracking: wallpaper.configuration.Tracking === undefined ? true : wallpaper.configuration.Tracking
    readonly property bool optBlink: wallpaper.configuration.Blink === undefined ? true : wallpaper.configuration.Blink
    readonly property bool optGlitch: wallpaper.configuration.Glitch === undefined ? true : wallpaper.configuration.Glitch
    readonly property bool optCrt: wallpaper.configuration.Crt === undefined ? true : wallpaper.configuration.Crt
    readonly property bool optSignature: wallpaper.configuration.Signature === undefined ? true : wallpaper.configuration.Signature
    readonly property bool optClickBlink: wallpaper.configuration.ClickBlink !== false
    property string lastClick: ""
    property real elapsed: 0.0
    property vector2d pointer: Qt.vector2d(0.5, 0.5)
    property real yaw: 0.0
    property real pitch: 0.0
    property real yawVelocity: 0.0
    property real pitchVelocity: 0.0
    property real pupil: 1.0
    property real lidOpen: 0.72
    property real threat: 0.0
    property real clickPulse: 0.0
    property real glitch: 0.0
    property real blinkTime: -1.0
    readonly property real blinkInterval: Math.max(1, Number(wallpaper.configuration.BlinkInterval || 5))
    readonly property real blinkDuration: Math.max(100, Number(wallpaper.configuration.BlinkDuration || 240)) / 1000
    readonly property bool blinkRandom: wallpaper.configuration.BlinkRandom !== false
    property real nextBlink: blinkInterval
    onBlinkIntervalChanged: nextBlink = elapsed + blinkInterval
    onOptBlinkChanged: { blinkTime = -1; nextBlink = elapsed + blinkInterval }
    readonly property real renderScale: 1.0
    readonly property int selectedTheme: Math.max(0, Math.min(5, Number(wallpaper.configuration.Theme || 0)))
    readonly property var palettes: [
        { bg: Qt.vector3d(0.012, 0.012, 0.016), env: Qt.vector3d(1.0, 0.15, 0.18), iris: Qt.vector3d(1.0, 0.12, 0.16), sclera: Qt.vector3d(1.0, 0.24, 0.27), vein: Qt.vector3d(1.0, 0.12, 0.10), pattern: Qt.vector3d(1.0, 0.95, 0.96), seal: Qt.vector3d(1.0, 0.93, 0.95) },
        { bg: Qt.vector3d(0.008, 0.028, 0.018), env: Qt.vector3d(0.25, 1.0, 0.45), iris: Qt.vector3d(0.25, 1.0, 0.45), sclera: Qt.vector3d(0.35, 1.0, 0.52), vein: Qt.vector3d(0.20, 0.95, 0.45), pattern: Qt.vector3d(0.80, 1.0, 0.88), seal: Qt.vector3d(0.85, 1.0, 0.90) },
        { bg: Qt.vector3d(0.008, 0.016, 0.035), env: Qt.vector3d(0.45, 0.75, 1.0), iris: Qt.vector3d(0.45, 0.75, 1.0), sclera: Qt.vector3d(0.58, 0.82, 1.0), vein: Qt.vector3d(0.45, 0.75, 1.0), pattern: Qt.vector3d(0.85, 0.95, 1.0), seal: Qt.vector3d(0.90, 0.97, 1.0) },
        { bg: Qt.vector3d(0.020, 0.020, 0.022), env: Qt.vector3d(0.85, 0.85, 0.88), iris: Qt.vector3d(0.85, 0.85, 0.88), sclera: Qt.vector3d(0.88, 0.88, 0.92), vein: Qt.vector3d(0.80, 0.80, 0.85), pattern: Qt.vector3d(1.0, 1.0, 1.0), seal: Qt.vector3d(1.0, 1.0, 1.0) },
        { bg: Qt.vector3d(0.020, 0.010, 0.040), env: Qt.vector3d(0.62, 0.30, 1.0), iris: Qt.vector3d(0.62, 0.28, 1.0), sclera: Qt.vector3d(0.70, 0.45, 0.95), vein: Qt.vector3d(0.65, 0.30, 1.0), pattern: Qt.vector3d(0.82, 0.55, 1.0), seal: Qt.vector3d(0.93, 0.86, 1.0) },
        { bg: Qt.vector3d(0.040, 0.010, 0.028), env: Qt.vector3d(1.0, 0.35, 0.62), iris: Qt.vector3d(1.0, 0.35, 0.62), sclera: Qt.vector3d(1.0, 0.48, 0.65), vein: Qt.vector3d(1.0, 0.38, 0.62), pattern: Qt.vector3d(1.0, 0.60, 0.80), seal: Qt.vector3d(1.0, 0.90, 0.95) }
    ]
    readonly property var glyphs: [".", ":", ";", "+", "=", "*", "#", "%", "@", "0", "1"]

    Timer {
        interval: Math.round(1000 / Math.max(15, root.optFps))
        repeat: true
        running: root.visible
        onTriggered: root.tick(interval / 1000.0)
    }

    function tick(dt) {
        elapsed += dt;
        const t = elapsed;
        const mx = optTracking ? pointer.x * 2.0 - 1.0 : 0.0;
        const my = optTracking ? pointer.y * 2.0 - 1.0 : 0.0;
        const sx = (0.014 * Math.sin(t * 7.3) + 0.008 * Math.cos(t * 17.1));
        const sy = (0.010 * Math.cos(t * 6.1) + 0.006 * Math.sin(t * 14.9));
        const desiredYaw = Math.max(-0.62, Math.min(0.62, mx * 0.56 + sx));
        const desiredPitch = Math.max(-0.46, Math.min(0.46, my * 0.44 + sy));
        yawVelocity += ((desiredYaw - yaw) * 78.0 - yawVelocity * 14.5) * dt;
        pitchVelocity += ((desiredPitch - pitch) * 78.0 - pitchVelocity * 14.5) * dt;
        yaw += yawVelocity * dt;
        pitch += pitchVelocity * dt;

        const distance = Math.sqrt(mx * mx + my * my);
        const proximity = Math.max(0.0, Math.min(1.0, 1.0 - distance / 0.85));
        threat = Math.max(0.0, Math.min(1.6, proximity * 0.85 + clickPulse * 0.9));
        const targetPupil = Math.max(0.35, Math.min(2.2, (1.12 - 0.46 * proximity - 0.25 * clickPulse)));
        pupil += (targetPupil - pupil) * Math.min(1.0, dt * 11.0);

        if (optBlink && t > nextBlink && blinkTime < 0.0) {
            blinkTime = 0.0;
            nextBlink = t + blinkInterval * (blinkRandom ? 0.7 + Math.random() * 0.6 : 1.0);
        }
        let blinkCurve = 0.0;
        if (blinkTime >= 0.0) {
            blinkTime += dt;
            if (blinkTime < blinkDuration)
                blinkCurve = Math.sin(blinkTime / blinkDuration * Math.PI);
            else
                blinkTime = -1.0;
        }
        const baseLid = 0.72 - 0.14 * clickPulse - 0.06 * proximity;
        lidOpen = Math.max(0.02, Math.min(0.95, baseLid * (1.0 - blinkCurve)));
        clickPulse = Math.max(0.0, clickPulse - dt * 2.2);
        glitch = Math.max(0.0, glitch - dt * 3.5);
    }

    Canvas {
        id: glyphAtlas
        width: 58 * 8
        height: 96 * 3
        visible: false
        renderTarget: Canvas.FramebufferObject

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            ctx.clearRect(0, 0, width, height);
            ctx.fillStyle = "white";
            ctx.font = "bold 84px monospace";
            ctx.textAlign = "center";
            ctx.textBaseline = "middle";
            for (let i = 0; i < root.glyphs.length; ++i)
                ctx.fillText(root.glyphs[i], (i % 8) * 58 + 29, (Math.floor(i / 8) + 0.53) * 96);
        }

        Component.onCompleted: requestPaint()
    }

    ShaderEffect {
        anchors.centerIn: parent
        width: parent.width * root.renderScale
        height: parent.height * root.renderScale
        scale: 1.0 / root.renderScale

        property vector2d uRes: Qt.vector2d(width, height)
        property vector2d uCell: Qt.vector2d(width / root.optDensity, width / root.optDensity * 1.6)
        property vector2d uGrid: Qt.vector2d(width / uCell.x, height / uCell.y)
        property real uAspect: (width / Math.max(height, 1)) * 1.1117
        property real uTime: root.elapsed
        property real uYaw: root.yaw
        property real uPitch: root.pitch
        property real uPupil: root.pupil
        property real uLid: (root.optBlink || root.optClickBlink) ? root.lidOpen : 0.72
        property real uThreat: root.threat
        property real uGlitch: root.optGlitch ? root.glitch : -1.0
        property real uEyeScale: root.optEyeSize / 100
        property vector2d uEyeOff: Qt.vector2d(0, 0)
        property vector3d uBg: root.palettes[root.selectedTheme].bg
        property vector3d uEnv: root.palettes[root.selectedTheme].env
        property vector3d uIris: root.palettes[root.selectedTheme].iris
        property vector3d uSclera: root.palettes[root.selectedTheme].sclera
        property vector3d uVeinCol: root.palettes[root.selectedTheme].vein
        property vector3d uPatCol: root.palettes[root.selectedTheme].pattern
        property vector3d uSealCol: root.palettes[root.selectedTheme].seal
        property real uEnvMix: 1.0
        property real uIrisDepth: 1.0
        property real uVeinAmt: 1.0
        property int uPatMode: 0
        property real uPatScale: 1.0
        property real uPatRot: 0.0
        property real uPatGain: 0.72
        property real uPatTex: 0.88
        property real uPatRim: 0.78
        property real uSealSize: 0.19
        property real uSealRot: 0.0
        property real uSealOp: 0.95
        property real uSealGlowAmt: 0.55
        property int uSealOn: 0
        property int uSealRGB: 0
        property real uGrain: root.optCrt ? 1.0 : 0.0
        property real uGamma: root.optBrightness / 100
        property real uVignette: 0.25
        property int uInvert: 0
        property vector2d uAtlasGrid: Qt.vector2d(8, 3)
        property variant uSealTex: glyphAtlas
        property variant uSealGlow: glyphAtlas
        property variant uAtlas: glyphAtlas

        vertexShader: "shaders/native.vert.qsb"
        fragmentShader: "shaders/native.frag.qsb"
    }


    Text {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: parent.width * 0.025
        anchors.bottomMargin: Math.max(65, parent.height * 0.05)

        text: "LOWERES // CRIMSON EYE"
        visible: root.optSignature
        color: "#995057"

        font.family: "monospace"
        font.pixelSize: Math.max(12, parent.height * 0.018)
        font.letterSpacing: 4
        opacity: 0.85
        z: 10
    }

    CrimsonDBus.Properties {
        id: cursorBus
        busType: CrimsonDBus.BusType.Session
        service: "org.loweres.CrimsonCursor"
        path: "/Cursor"
        iface: "org.loweres.CrimsonCursor"
        onPropertiesChanged: function(interfaceName, changedProperties, invalidatedProperties) {
            if (changedProperties.Click !== undefined) {
                var click = String(changedProperties.Click)
                if (click !== root.lastClick) {
                    root.lastClick = click
                    if (root.optClickBlink && root.blinkTime < 0)
                        root.blinkTime = 0.0
                }
            }
            if (root.optTracking && changedProperties.Position !== undefined)
                root.applyGlobalCursor(changedProperties.Position)
        }
        onRefreshed: {
            if (root.optTracking && properties.Position !== undefined)
                root.applyGlobalCursor(properties.Position)
        }
    }
    function applyGlobalCursor(value) {
        var a = String(value).split(",")
        if (a.length !== 2 || !isFinite(Number(a[0])) || !isFinite(Number(a[1]))) return
        root.pointer = Qt.vector2d(Math.max(0, Math.min(1, Number(a[0]) / Math.max(root.width, 1))),
                                  Math.max(0, Math.min(1, Number(a[1]) / Math.max(root.height, 1))))
    }


    MouseArea {
        anchors.fill: parent
        hoverEnabled: false
        acceptedButtons: Qt.LeftButton
        onPressed: function(mouse) {
            
            root.clickPulse = 1.0;
            root.glitch = 0.85;
            
            mouse.accepted = false;
        }

    }
}
