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
    property bool diagnostics: false
    property double seed: 372042
    property var catalog: Catalog.scenes
    function wallNow(): double { return Date.now() }
    readonly property bool running: visible && !paused && Window.window !== null
        && Window.window.visibility !== Window.Hidden && Window.window.visibility !== Window.Minimized
    readonly property var scene: catalog.find(entry => entry.id === mode)
    readonly property color foreground: paletteName === "amber" ? "#DBAD62"
        : paletteName === "cyan" ? "#81BFBF" : "#64B878"
    readonly property alias clockText: clock.text
    readonly property var rowModel: grid.rowModel
    property bool failed: false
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
        const activeScene = failed ? null : scene
        const tick = scheduler.tick(now, activeScene ? activeScene.fps : 0, force)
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
                failed = true
                console.warn("ASCII Afterglow: " + mode + ": " + error)
                dispatch(true)
                return
            }
        }
        deadline.interval = tick.delay
        deadline.restart()
    }

    onSceneChanged: {
        failed = false
        scheduler = Scheduler.createScheduler()
        grid.render(null, 0, seed)
        dispatch(true)
    }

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

    Text {
        id: clock
        visible: root.clockSource !== "host"
        x: root.rightCorner ? root.width - width - 12 : 12
        y: 12
        color: root.foreground
        font.family: "monospace"
        font.pixelSize: Math.max(8, Math.min(34, Math.floor(root.width / 9), Math.floor(root.height / 5)))
        textFormat: Text.PlainText
        wrapMode: Text.NoWrap
    }

    Components.GridView {
        id: grid
        x: 12
        y: clock.visible ? Math.min(root.height, clock.y + clock.height + 8) : 12
        width: Math.max(0, root.width - 24)
        height: Math.max(0, root.height - y - 12)
        foreground: root.foreground
        visible: root.scene !== undefined && !root.failed
        onColsChanged: root.dispatch(true)
        onRowsChanged: root.dispatch(true)
    }
}
