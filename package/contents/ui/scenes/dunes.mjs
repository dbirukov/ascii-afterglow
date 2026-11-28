const glyphs = ".:-=+";

export const scene = {
    apiVersion: 1,
    id: "dunes",
    label: "Dunes",
    fps: 3,
    draw(frame, put) {
        const { cols, rows, elapsedSeconds, cellAspect } = frame;
        const height = rows - 1;
        const slope = 2 * Math.PI * cellAspect / Math.max(1, height);
        for (let layer = 0; layer < glyphs.length; layer++) {
            const base = 0.24 + layer * 0.13;
            const amplitude = 0.07 + layer * 0.012;
            const offset = layer * 0.92 - elapsedSeconds * (0.31 + layer * 0.06);
            for (let x = 0; x < cols; x++) {
                const phase = x * slope + offset;
                const crest = Math.sin(phase) + 0.25 * Math.sin(2 * phase + 0.8);
                put(x, Math.round(height * (base + amplitude * crest)), glyphs[layer]);
            }
        }
    }
};
