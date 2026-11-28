import { seededRandom } from "./seeded-random.mjs";

const glyphs = ".:*+@";
const starCount = 144;
const travelSeconds = 12;

export const scene = {
    apiVersion: 1,
    id: "star-field",
    label: "Star field",
    fps: 4,
    draw(frame, put) {
        const { cols, rows, cellAspect, elapsedSeconds, seed } = frame;
        const random = seededRandom(seed);
        const spread = Math.max(cols * cellAspect, rows) * 0.8;
        const travel = (elapsedSeconds % travelSeconds) / travelSeconds;
        const centerX = cols / 2;
        const centerY = rows / 2;

        for (let star = 0; star < starCount; star++) {
            const x = (2 * random() - 1) * spread;
            const y = (2 * random() - 1) * spread;
            const progress = (random() + travel) % 1;
            const depth = 1.55 - 1.3 * progress;
            const screenX = Math.floor(centerX + x / (depth * cellAspect));
            const screenY = Math.floor(centerY + y / depth);
            if (screenX >= 0 && screenX < cols && screenY >= 0 && screenY < rows)
                put(screenX, screenY, glyphs[Math.floor(progress * glyphs.length)]);
        }
    }
};
