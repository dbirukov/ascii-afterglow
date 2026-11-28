import QtTest
import "../package/contents/ui/catalog.mjs" as Catalog
import "../package/contents/ui/grid.mjs" as Grid

TestCase {
    name: "Catalog"

    function test_descriptors() {
        Catalog.validate(Catalog.scenes)
        compare(Catalog.scenes.slice(0, 9).map(entry => entry.id), [
            "torus", "waves", "wire-cube", "orbit-rings", "star-field", "dunes",
            "rain", "pendulum-trace", "ripple-pool"
        ])
        compare(Catalog.choices().pop().id, "quiet-clock")
    }

    function test_shapes_data() {
        return Catalog.scenes.map(scene => ({ tag: scene.id, scene }))
    }

    function test_shapes(data) {
        const full = Grid.createGrid(96, 40)
        const first = full.render(data.scene, 0, 17, 0.49)
        verify(first.lines.some(line => line.trim().length > 0))
        for (const [cols, rows] of [[1, 1], [24, 38], [72, 30], [96, 40]]) {
            const grid = Grid.createGrid(cols, rows)
            const result = grid.render(data.scene, 2.375, 42, 0.52)
            compare(result.failure, null)
            compare(result.lines.length, rows)
            for (const line of result.lines) {
                compare(line.length, cols)
                verify(/^[ -~]+$/.test(line))
            }
            if (cols === 96)
                verify(result.lines.join("") !== first.lines.join(""))
        }
        compare(full.render(data.scene, 0, 17, 0.49).lines, first.lines)
    }
}
