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
        const { cols, rows, elapsedSeconds, seed } = frame;
        const random = seededRandom(seed);
        const travel = (elapsedSeconds % travelSeconds) / travelSeconds;

        for (let star = 0; star < starCount; star++) {
            const x = random() - 0.5;
            const y = random() - 0.5;
            const progress = (random() + travel) % 1;
            const depth = 1.55 - 1.3 * progress;
            const screenX = Math.floor(cols * (0.5 + x / depth));
            const screenY = Math.floor(rows * (0.5 + y / depth));
            if (screenX >= 0 && screenX < cols && screenY >= 0 && screenY < rows)
                put(screenX, screenY, glyphs[Math.floor(progress * glyphs.length)]);
        }
    }
};
