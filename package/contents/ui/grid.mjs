export function createGrid(cols, rows) {
    if (!Number.isInteger(cols) || cols < 1 || cols > 96
        || !Number.isInteger(rows) || rows < 1 || rows > 40)
        throw new RangeError("Grid dimensions out of bounds");

    const cells = new Array(cols * rows);
    return {
        render(scene, elapsedSeconds, seed, cellAspect) {
            cells.fill(" ");
            const frame = { cols, rows, elapsedSeconds, seed: seed >>> 0, cellAspect };
            let failure = null;
            try {
                if (scene) {
                    scene.draw(frame, (x, y, glyph) => {
                        if (!Number.isInteger(x) || !Number.isInteger(y)
                            || typeof glyph !== "string" || glyph.length !== 1
                            || glyph.charCodeAt(0) < 32 || glyph.charCodeAt(0) > 126)
                            throw new TypeError("Invalid scene cell");
                        if (x >= 0 && x < cols && y >= 0 && y < rows)
                            cells[y * cols + x] = glyph;
                    });
                }
            } catch (error) {
                cells.fill(" ");
                failure = String(error);
            }

            const lines = [];
            for (let row = 0; row < rows; row++)
                lines.push(cells.slice(row * cols, (row + 1) * cols).join(""));
            return { lines, failure };
        }
    };
}
