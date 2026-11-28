import QtTest
import "../package/contents/ui/catalog.mjs" as Catalog
import "../package/contents/ui/grid.mjs" as Grid

TestCase {
    name: "Catalog"

    function test_descriptors() {
        Catalog.validate(Catalog.scenes)
        compare(Catalog.scenes.slice(0, 10).map(entry => entry.id), [
            "torus", "waves", "wire-cube", "orbit-rings", "star-field", "dunes",
            "rain", "pendulum-trace", "ripple-pool", "matrix"
        ])
        compare(Catalog.choices().pop().id, "quiet-clock")
    }

    function test_matrixChangesCharactersAndBrightness() {
        const matrix = Catalog.scenes.find(scene => scene.id === "matrix")
        const grid = Grid.createGrid(96, 40)
        const first = grid.render(matrix, 0, 23, 0.5)
        const second = grid.render(matrix, 0.42, 23, 0.5)
        const firstCells = first.lines.join("")
        const secondCells = second.lines.join("")
        const firstShades = first.shades.join("")
        const secondShades = second.shades.join("")
        verify(firstCells.replace(/ /g, "").length > 900)
        verify(/[\uff66-\uff9d]/.test(firstCells))
        verify(/[0-9]/.test(firstCells))
        verify(/[:･+=.-]/.test(firstCells))
        for (const tier of ["1", "2", "3"])
            verify(firstShades.includes(tier))
        verify(firstCells.split("").some((glyph, index) =>
            glyph !== " " && secondCells[index] !== " " && glyph !== secondCells[index]))
        verify(firstShades !== secondShades)
    }

    function test_fieldCoverage() {
        const fields = ["waves", "star-field", "dunes", "rain", "pendulum-trace", "ripple-pool", "matrix"]
        for (const [cols, rows, aspect] of [[96, 40, 0.75], [50, 40, 0.6]]) {
            const grid = Grid.createGrid(cols, rows)
            for (const id of fields) {
                const scene = Catalog.scenes.find(entry => entry.id === id)
                let left = cols
                let right = 0
                let top = rows
                let bottom = 0
                for (const phase of [0.1, 1.8, 4.3]) {
                    const lines = grid.render(scene, phase, 372042, aspect).lines
                    lines.forEach((line, y) => {
                        for (let x = 0; x < cols; x++) {
                            if (line[x] !== " ") {
                                left = Math.min(left, x)
                                right = Math.max(right, x)
                                top = Math.min(top, y)
                                bottom = Math.max(bottom, y)
                            }
                        }
                    })
                }
                verify(right - left + 1 >= cols * 0.9, id + " width")
                verify(bottom - top + 1 >= rows * 0.7, id + " height")
            }
        }
    }

    function test_shapes_data() {
        return Catalog.scenes.map(scene => ({ tag: scene.id, scene }))
    }

    function test_shapes(data) {
        const full = Grid.createGrid(96, 40)
        const glyphs = data.scene.id === "matrix" ? /^[ -~\uff65-\uff9d]+$/ : /^[ -~]+$/
        const first = full.render(data.scene, 0, 17, 0.49)
        verify(first.lines.some(line => line.trim().length > 0))
        for (const [cols, rows] of [[1, 1], [24, 38], [72, 30], [96, 40]]) {
            const grid = Grid.createGrid(cols, rows)
            const result = grid.render(data.scene, 2.375, 42, 0.52)
            compare(result.failure, null)
            compare(result.lines.length, rows)
            for (const line of result.lines) {
                compare(line.length, cols)
                verify(glyphs.test(line))
            }
            if (cols === 96)
                verify(result.lines.join("") !== first.lines.join(""))
        }
        compare(full.render(data.scene, 0, 17, 0.49).lines, first.lines)
    }
}
