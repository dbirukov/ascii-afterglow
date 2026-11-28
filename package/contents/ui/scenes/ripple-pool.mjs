import { seededRandom } from "./seeded-random.mjs";

const glyphs = ".:-=+";

export const scene = {
    apiVersion: 1,
    id: "ripple-pool",
    label: "Ripple pool",
    fps: 4,
    draw(frame, put) {
        const { cols, rows, cellAspect, elapsedSeconds, seed } = frame;
        const random = seededRandom(seed);
        const width = cols * cellAspect;
        const spacing = Math.max(4, Math.min(width, rows) * 0.22);
        const cycle = 5;
        const phase = (elapsedSeconds % cycle) / cycle;
        const wide = width >= rows;
        const firstAlong = 0.20 + random() * 0.20;
        const firstAcross = 0.25 + random() * 0.50;
        const secondAlong = 0.60 + random() * 0.20;
        const secondAcross = 0.25 + random() * 0.50;
        const firstX = width * (wide ? firstAlong : firstAcross);
        const firstY = rows * (wide ? firstAcross : firstAlong);
        const secondX = width * (wide ? secondAlong : secondAcross);
        const secondY = rows * (wide ? secondAcross : secondAlong);
        const firstFront = phase * spacing;
        const secondFront = ((phase + 0.5) % 1) * spacing;
        const reach = Math.hypot(width, rows) * 0.6;

        function strength(dx, dy, front) {
            const radius = Math.sqrt(dx * dx + dy * dy);
            const contour = (Math.abs(radius - front) + spacing / 2) % spacing - spacing / 2;
            const edge = 1 - Math.abs(contour) / 0.85;
            return edge * (1 - Math.min(radius / reach, 1));
        }

        for (let row = 0; row < rows; row++) {
            const y = row + 0.5;
            for (let col = 0; col < cols; col++) {
                const x = (col + 0.5) * cellAspect;
                const ripples = Math.max(strength(x - firstX, y - firstY, firstFront),
                    strength(x - secondX, y - secondY, secondFront));
                if (ripples > 0) {
                    const index = Math.min(glyphs.length - 1, Math.floor(ripples * glyphs.length));
                    put(col, row, glyphs[index]);
                }
            }
        }
    }
};
