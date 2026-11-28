import { seededRandom } from "./seeded-random.mjs";

const heads = "23456789";
const trail = "o:..";
const columnSpacing = 4;

export const scene = {
    apiVersion: 1,
    id: "rain",
    label: "Rain",
    fps: 4,
    draw(frame, put) {
        const { cols, rows, elapsedSeconds, seed } = frame;
        const random = seededRandom(seed);
        const cycle = rows + trail.length + 4;

        for (let start = 0; start < cols; start += columnSpacing) {
            const x = start + Math.floor(random() * Math.min(columnSpacing, cols - start));
            const speed = 3 + random() * 5;
            const offset = random() * cycle;
            const fall = (elapsedSeconds % (cycle / speed)) * speed;
            const head = Math.floor((offset + fall) % cycle);
            const glyph = heads[Math.floor(random() * heads.length)];

            if (head < rows)
                put(x, head, glyph);
            for (let i = 0; i < trail.length; i++) {
                const y = head - i - 1;
                if (y >= 0 && y < rows)
                    put(x, y, trail[i]);
            }
        }
    }
};
