import QtQuick
import QtQuick.Window
import "." as Components
import "catalog.mjs" as Catalog
import "scheduler.mjs" as Scheduler

Rectangle {
    id: root

    property string mode: "torus"
    property string paletteName: "green"
    property string clockSource: "built-in"
    property bool paused: false
    property bool previewMode: false
    property int sceneFpsOverride: 0
    property bool diagnostics: false
    property double seed: 372042
    property var catalog: Catalog.scenes
    function wallNow(): double { return Date.now() }
    readonly property bool running: visible && !paused && Window.window !== null
        && Window.window.visibility !== Window.Hidden && Window.window.visibility !== Window.Minimized
    readonly property var scene: catalog.find(entry => entry.id === mode)
    readonly property bool useAnimationFrames: previewMode || sceneFpsOverride > 0
    readonly property bool frameDriven: useAnimationFrames && running && !!scene && !failed
    readonly property color foreground: paletteName === "amber" ? "#DBAD62"
        : paletteName === "cyan" ? "#81BFBF" : "#64B878"
    readonly property bool builtInClock: clockSource !== "host"
    readonly property real margin: Math.min(12, Math.floor(Math.min(width, height) / 12))
    readonly property alias clockText: clock.text
    readonly property var rowModel: grid.rowModel
    readonly property bool failed: failedModes.includes(mode)
    property var failedModes: []
    property bool ready: false
    property int callbacks: 0
    property int frames: 0
    property bool rightCorner: false
    property var scheduler: Scheduler.createScheduler()

    color: "black"
    clip: true

    function dispatch(force) {
        if (!ready || !running)
            return
        const now = wallNow()
        const activeScene = failedModes.includes(mode) ? null : scene
        const renderEveryFrame = previewMode && !!activeScene
        const fps = activeScene ? (sceneFpsOverride || activeScene.fps) : 0
        const tick = scheduler.tick(now, fps, force, builtInClock, renderEveryFrame)
        if (tick.clock) {
            const local = new Date(now)
            clock.text = Qt.formatTime(local, "HH:mm") + "\n" + Qt.formatDate(local, "yyyy-MM-dd")
            rightCorner = Math.floor(now / 300000) % 2 !== 0
        }
        if (tick.draw || force) {
            const error = grid.render(activeScene, tick.elapsedSeconds, seed)
            if (tick.draw)
                frames++
            if (error) {
                failedModes = failedModes.concat(mode)
                console.warn("ASCII Afterglow: " + mode + ": " + error)
                dispatch(true)
                return
            }
        }
        if (!(useAnimationFrames && activeScene) && tick.delay > 0) {
            deadline.interval = tick.delay
            deadline.restart()
        } else {
            deadline.stop()
        }
    }

    onSceneChanged: {
        scheduler = Scheduler.createScheduler()
        grid.render(null, 0, seed)
        dispatch(true)
    }

    onBuiltInClockChanged: dispatch(true)
    onSceneFpsOverrideChanged: dispatch(true)

    onRunningChanged: {
        if (running) {
            dispatch(true)
        } else {
            deadline.stop()
            scheduler.suspend()
        }
    }

    Component.onCompleted: {
        ready = true
        if (diagnostics)
            console.info("ASCII Afterglow view created")
        dispatch(true)
    }

    Component.onDestruction: {
        if (diagnostics)
            console.info("ASCII Afterglow view destroyed; callbacks=" + callbacks + " frames=" + frames)
    }

    Timer {
        id: deadline
        onTriggered: {
            root.callbacks++
            root.dispatch(false)
        }
    }

    FrameAnimation {
        running: root.frameDriven
        onTriggered: root.dispatch(false)
    }

    Rectangle {
        anchors.fill: clock
        anchors.margins: -5
        color: "black"
        visible: root.previewMode && clock.visible
        z: 1
    }

    Text {
        id: clock
        z: 2
        visible: root.builtInClock
        x: root.rightCorner ? root.width - width - root.margin : root.margin
        y: root.margin
        color: root.foreground
        font.family: "monospace"
        font.pixelSize: Math.max(1, Math.floor(Math.min(34, (root.width - 2 * root.margin) / 7, root.height / 4)))
        textFormat: Text.PlainText
        wrapMode: Text.NoWrap
    }

    Components.GridView {
        id: grid
        x: root.previewMode ? 0 : root.margin
        y: root.previewMode ? 0 : clock.visible
            ? Math.min(root.height, clock.y + clock.height + root.margin) : root.margin
        width: root.previewMode ? root.width : Math.max(0, root.width - 2 * root.margin)
        height: root.previewMode ? root.height : Math.max(0, root.height - y - root.margin)
        fillViewport: root.previewMode
        foreground: root.foreground
        visible: root.scene !== undefined && !root.failed
        onColsChanged: root.dispatch(true)
        onRowsChanged: root.dispatch(true)
    }
}
