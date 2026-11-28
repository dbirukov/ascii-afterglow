import QtQuick
import QtTest
import "../package/contents/ui" as Ui
import "../package/contents/ui/grid.mjs" as Grid
import "../package/contents/ui/catalog.mjs" as Catalog
import "../package/contents/ui/scheduler.mjs" as Scheduler
import "fixtures/star-sweep.mjs" as Fixture

TestCase {
    name: "Grid"

    Component {
        id: gridView
        Ui.GridView { width: 3840; height: 2160; fontFamily: "DejaVu Sans Mono" }
    }

    function test_fixture() {
        Catalog.validate(Catalog.scenes.concat([Fixture.scene]))
        verifyException(() => Catalog.validate([Fixture.scene, Fixture.scene]))
        const first = Grid.createGrid(5, 3)
        const second = Grid.createGrid(1, 1)
        const golden = ["     ", "  *  ", "     "]
        compare(first.render(Fixture.scene, 4, 7, 0.5).lines, golden)
        compare(second.render(Fixture.scene, 0, 8, 0.5).lines, ["*"])
        compare(first.render(Fixture.scene, 4, 7, 0.5).lines, golden)
    }

    function test_cellContract() {
        const grid = Grid.createGrid(3, 1)
        const scene = { draw: (frame, put) => {
            put(-1, 0, "X")
            put(0, 0, "X")
            put(0, 0, "<")
            put(1, 0, "&")
            put(2, 0, ">")
        }}
        compare(grid.render(scene, 0, 0, 0.5).lines, ["<&>"])
        for (const glyph of ["xx", "\n", "é", 7]) {
            const invalid = { draw: (frame, put) => {
                put(0, 0, "*")
                put(1, 0, glyph)
            }}
            const result = grid.render(invalid, 0, 0, 0.5)
            verify(result.failure)
            compare(result.lines, ["   "])
        }
        const throwing = { draw: (frame, put) => {
            put(0, 0, "*")
            throw new Error("fixture")
        }}
        compare(grid.render(throwing, 0, 0, 0.5).lines, ["   "])
    }

    function test_halfWidthKanaOptIn() {
        const grid = Grid.createGrid(4, 1)
        const scene = { draw: (frame, put) => put(0, 0, "ｶ", 2) }
        verify(grid.render(scene, 0, 0, 0.5).failure)
        scene.glyphStyle = "mirrored-kana"
        const result = grid.render(scene, 0, 0, 0.5)
        compare(result.lines, ["ｶ   "])
        compare(result.shades, ["2333"])
        scene.draw = (frame, put) => put(0, 0, "カ")
        verify(grid.render(scene, 0, 0, 0.5).failure)
    }

    function test_shading() {
        const grid = Grid.createGrid(4, 1)
        const shaded = { draw: (frame, put) => {
            put(0, 0, "<", 1)
            put(1, 0, "&", 2)
            put(2, 0, ">")
            put(3, 0, "X", 1)
            put(3, 0, "#")
        }}
        const result = grid.render(shaded, 0, 0, 0.5)
        compare(result.lines, ["<&>#"])
        compare(result.shades, ["1233"])
        compare(Grid.shadeLayer(result.lines[0], result.shades[0], "1"), "<   ")
        compare(Grid.shadeLayer(result.lines[0], result.shades[0], "2"), " &  ")
        compare(Grid.shadeLayer(result.lines[0], result.shades[0], "3"), "  >#")
        const invalid = { draw: (frame, put) => put(0, 0, "X", 4) }
        verify(grid.render(invalid, 0, 0, 0.5).failure)
        compare(grid.render(null, 0, 0, 0.5).shades, [""])
    }

    function test_gridView() {
        const view = createTemporaryObject(gridView, this)
        verify(view.cols <= 96 && view.rows <= 40 && view.cellAspect > 0)
        compare(view.render(Fixture.scene, 4, 0), null)
        compare(view.rowModel.count, view.rows)
        view.width = 220
        view.height = 100
        view.render(null, 0, 0)
        compare(view.rowModel.count, view.rows)
        compare(view.rowModel.get(0).glyphs.trim(), "")
    }

    function test_gridFillsWideViewport() {
        const view = createTemporaryObject(gridView, this, { width: 1600, height: 720 })
        verify(view.cols * view.columnPitch < view.width)
        view.fillViewport = true
        compare(view.cols * view.columnPitch, view.width)
        compare(view.rows * view.rowPitch, view.height)
        compare(view.cellAspect, view.columnPitch / view.rowPitch)
        verify(view.renderFont.letterSpacing > 0)
    }

    function test_deadlines() {
        const scheduler = Scheduler.createScheduler()
        compare(scheduler.tick(59900, 4).delay, 100)
        const midnight = scheduler.tick(60000, 4)
        verify(midnight.clock)
        verify(!midnight.draw)
        const late = scheduler.tick(60600, 4)
        compare(late.elapsedSeconds, 0.7)
        compare(late.delay, 50)
        scheduler.suspend()
        const wake = scheduler.tick(900000, 4)
        verify(wake.draw && wake.clock)
        compare(wake.elapsedSeconds, late.elapsedSeconds)
        compare(scheduler.tick(900001, 0).delay, 59999)
        compare(scheduler.tick(900001, 0, true, false).delay, 0)
        const correction = scheduler.tick(300000, 4, true)
        compare(correction.elapsedSeconds, 0.701)
    }

    function test_smoothDeadline() {
        const scheduler = Scheduler.createScheduler()
        compare(scheduler.tick(0, 60, true, false).delay, 17)
        verify(!scheduler.tick(16, 60, false, false).draw)
        const next = scheduler.tick(17, 60, false, false)
        verify(next.draw)
        compare(next.delay, 17)
    }

    function verifyException(callback) {
        let threw = false
        try { callback() } catch (error) { threw = true }
        verify(threw)
    }
}
