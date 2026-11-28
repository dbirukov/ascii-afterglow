import { seededRandom } from "./seeded-random.mjs";

const characters = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ+-=<>[]{}";
const trail = 0.55;

export const scene = {
    apiVersion: 1,
    id: "matrix",
    label: "Matrix",
    fps: 6,
    draw({ cols, rows, elapsedSeconds, seed }, put) {
        const random = seededRandom(seed);
        const cycle = rows * (1 + trail);
        const time = Math.floor(elapsedSeconds * 12);
        for (let x = 0; x < cols; x++) {
            const stream = Math.floor(random() * 0xffffffff);
            const speed = 10 + random() * 18;
            const offset = random() * cycle;
            const head = (offset + elapsedSeconds * speed) % cycle;
            const length = Math.max(2, Math.ceil(rows * (0.42 + random() * 0.43)));

            for (let y = 0; y < rows; y++) {
                const behind = head - y;
                if (behind < 0 || behind >= length)
                    continue;
                const phase = time + (stream & 15);
                const key = (stream ^ Math.imul(y + 1, 0x85ebca6b)
                    ^ Math.imul(Math.floor(phase / (2 + (y % 5))), 0x9e3779b1)) >>> 0;
                const mixed = Math.imul(key ^ (key >>> 16), 0x7feb352d) >>> 0;
                const flicker = (mixed >>> 28) / 16;
                const glow = 1 - behind / length + flicker * 0.45;
                const intensity = behind < 1 || glow >= 0.86 ? 3 : glow >= 0.48 ? 2 : 1;
                put(x, y, characters[mixed % characters.length], intensity);
            }
        }
    }
};
