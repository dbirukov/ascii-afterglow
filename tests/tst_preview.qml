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
            { tag: "torus-start", scene: 0, phase: 0, row: 4, golden: "   2AX,..,XA2   " },
            { tag: "torus-turned", scene: 0, phase: 2, row: 4, golden: "   AHGSSSMA3    " },
            { tag: "waves-start", scene: 1, phase: 0, row: 4, golden: "*~.-~~+=-.-~+*+ " },
            { tag: "waves-turned", scene: 1, phase: 2, row: 4, golden: " -==#~.-==++~..-" }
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
}
