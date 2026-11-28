export function createGrid(cols, rows) {
    if (!Number.isInteger(cols) || cols < 1 || cols > 96
        || !Number.isInteger(rows) || rows < 1 || rows > 40)
        throw new RangeError("Grid dimensions out of bounds");

    const cells = new Array(cols * rows);
    const brightness = new Uint8Array(cells.length);
    return {
        render(scene, elapsedSeconds, seed, cellAspect) {
            cells.fill(" ");
            brightness.fill(3);
            let hasShading = false;
            const allowedGlyph = scene?.glyphStyle === "mirrored-kana"
                ? /^[ -~\uff65-\uff9d]$/ : /^[ -~]$/;
            const frame = { cols, rows, elapsedSeconds, seed: seed >>> 0, cellAspect };
            let failure = null;
            try {
                if (scene) {
                    scene.draw(frame, (x, y, glyph, intensity = 3) => {
                        if (!Number.isInteger(x) || !Number.isInteger(y)
                            || typeof glyph !== "string" || glyph.length !== 1 || !allowedGlyph.test(glyph)
                            || !Number.isInteger(intensity) || intensity < 1 || intensity > 3)
                            throw new TypeError("Invalid scene cell");
                        if (x >= 0 && x < cols && y >= 0 && y < rows) {
                            const index = y * cols + x;
                            cells[index] = glyph;
                            brightness[index] = intensity;
                            hasShading = hasShading || intensity < 3;
                        }
                    });
                }
            } catch (error) {
                cells.fill(" ");
                hasShading = false;
                failure = String(error);
            }

            const lines = [];
            const shades = [];
            for (let row = 0; row < rows; row++) {
                const start = row * cols;
                lines.push(cells.slice(start, start + cols).join(""));
                const levels = hasShading ? brightness.subarray(start, start + cols).join("") : "";
                shades.push(/[12]/.test(levels) ? levels : "");
            }
            return { lines, shades, failure };
        }
    };
}

export function shadeLayer(glyphs, shades, level) {
    let layer = "";
    for (let col = 0; col < glyphs.length; col++)
        layer += shades[col] === level ? glyphs[col] : " ";
    return layer;
}
