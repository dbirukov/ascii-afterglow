const glyphs = ".:-=+*#@";

export const scene = {
    apiVersion: 1,
    id: "pendulum-trace",
    label: "Pendulum trace",
    fps: 4,
    draw(frame, put) {
        const { cols, rows, elapsedSeconds, cellAspect } = frame;
        const centerX = (cols - 1) / 2;
        const centerY = (rows - 1) / 2;
        const span = Math.min((cols - 1) * cellAspect, rows - 1);
        const width = 0.47 * (span / cellAspect);
        const height = 0.4 * span;
        const head = elapsedSeconds * 0.62 % (2 * Math.PI);
        const samples = 4 * Math.max(cols, rows);
        for (let sample = 0; sample <= samples; sample++) {
            const progress = sample / samples;
            const phase = head - 2.3 * (1 - progress);
            const x = Math.round(centerX + width * Math.sin(2 * phase + 0.6));
            const y = Math.round(centerY + height * Math.sin(3 * phase));
            const glyph = glyphs[Math.round(progress * (glyphs.length - 1))];
            put(x, y, glyph);
        }
    }
};
