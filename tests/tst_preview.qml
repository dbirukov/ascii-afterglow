import QtQuick
import QtQuick.Window
import QtTest
import "../package/contents/ui" as Ui
import "../package/contents/ui/catalog.mjs" as Catalog
import "../package/contents/ui/grid.mjs" as Grid
import "../package/contents/ui/scenes/torus.mjs" as Torus

TestCase {
    id: testCase
    name: "Preview"

    Component {
        id: viewWindow
        Window {
            width: 640
            height: 400
            visible: true
            property double testTime: new Date(2024, 1, 28, 23, 59).getTime()
            property alias view: afterglow

            Ui.Afterglow {
                id: afterglow
                anchors.fill: parent
                function wallNow(): double { return testTime }
            }
        }
    }

    function test_golden_data() {
        return [
            { tag: "torus-start", scene: 0, phase: 0, row: 4, golden: " h2Xi,X   s2335X" },
            { tag: "torus-turned", scene: 0, phase: 2, row: 4, golden: " MG#S#GSGGHMh3A " },
            { tag: "waves-start", scene: 1, phase: 0, row: 4, golden: "*~~~~=++~-.-++**" },
            { tag: "waves-turned", scene: 1, phase: 2, row: 4, golden: ".~+*#*=~=~=++~.." }
        ]
    }

    function test_golden(data) {
        const grid = Grid.createGrid(16, 9)
        const result = grid.render(Catalog.scenes[data.scene], data.phase, 13, 0.5)
        compare(result.failure, null)
        compare(result.lines[data.row], data.golden)
        if (data.scene === 0) {
            const reverse = { draw: (frame, put) => Torus.drawTorus(frame, put, true) }
            compare(grid.render(reverse, data.phase, 13, 0.5).lines, result.lines)
        }
    }

    function test_clockAndLifecycle() {
        const win = createTemporaryObject(viewWindow, testCase)
        const view = win.view
        tryCompare(view, "clockText", "23:59\n2024-02-28")
        verify(view.frames > 0)
        tryVerify(() => view.rowModel.count > 0)
        view.paused = true
        const callbacks = view.callbacks
        const frames = view.frames
        wait(220)
        compare(view.callbacks, callbacks)
        compare(view.frames, frames)
        win.testTime += 60000
        view.paused = false
        tryCompare(view, "clockText", "00:00\n2024-02-29")
        compare(view.frames, frames + 1)
        view.mode = "waves"
        const beforeResize = view.rowModel.count
        win.height = 130
        tryVerify(() => view.rowModel.count < beforeResize)
        view.mode = "quiet-clock"
        for (let row = 0; row < view.rowModel.count; row++)
            compare(view.rowModel.get(row).glyphs.trim(), "")
    }

    function test_quietAndFailure() {
        const win = createTemporaryObject(viewWindow, testCase)
        const view = win.view
        const fixture = { id: "broken", fps: 6, draw: (frame, put) => {
            put(0, 0, "*")
            throw new Error("fixture")
        }}
        view.catalog = Catalog.scenes.concat([fixture])
        ignoreWarning("ASCII Afterglow: broken: Error: fixture")
        view.mode = "broken"
        tryCompare(view, "failed", true)
        for (let row = 0; row < view.rowModel.count; row++)
            compare(view.rowModel.get(row).glyphs.trim(), "")
        view.mode = "obsolete"
        const frames = view.frames
        view.mode = "broken"
        verify(view.failed)
        compare(view.frames, frames)
        view.mode = "obsolete"
        view.paletteName = "obsolete"
        compare(view.foreground, "#64b878")
        compare(view.clockText, "23:59\n2024-02-28")
        view.clockSource = "host"
        const callbacks = view.callbacks
        wait(220)
        compare(view.callbacks, callbacks)
        view.clockSource = "built-in"
        win.testTime += 120000
        win.hide()
        tryCompare(view, "running", false)
        win.show()
        tryCompare(view, "clockText", "00:01\n2024-02-29")
    }

    function test_standalonePreviewUpdatesOnDisplayFrames() {
        const component = Qt.createComponent("../preview/Main.qml")
        compare(component.status, Component.Ready, component.errorString())
        const win = createTemporaryObject(component, testCase)
        const view = win.contentItem.children.find(item => item.previewMode === true)
        verify(view)
        view.mode = "matrix"
        tryVerify(() => view.rowModel.count > 0 && view.rowModel.get(0).shades !== "")
        const startingFrame = view.frames
        const startingCallbacks = view.callbacks
        tryVerify(() => view.frames >= startingFrame + 12, 700)
        compare(view.callbacks, startingCallbacks)
        view.paused = true
        const pausedFrame = view.frames
        wait(120)
        compare(view.frames, pausedFrame)
        view.paused = false
        tryVerify(() => view.frames > pausedFrame + 1)
        view.mode = "quiet-clock"
        const quietFrame = view.frames
        wait(120)
        compare(view.frames, quietFrame)
    }

    function test_switching() {
        const win = createTemporaryObject(viewWindow, testCase)
        const view = win.view
        const choices = Catalog.choices()
        for (let round = 0; round < 100; round++) {
            const selected = choices[round % choices.length]
            view.mode = selected.id
            view.paletteName = ["green", "amber", "cyan"][round % 3]
            if (selected.id === "quiet-clock") {
                for (let row = 0; row < view.rowModel.count; row++)
                    compare(view.rowModel.get(row).glyphs.trim(), "")
            } else {
                verify(!view.failed)
            }
        }
        compare(view.foreground, "#64b878")
    }
}
