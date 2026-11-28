import { seededRandom } from "./seeded-random.mjs";

const characters = "ｦｧｨｩｪｫｬｭｮｯｰｱｲｳｴｵｶｷｸｹｺｻｼｽｾｿﾀﾁﾂﾃﾄﾅﾆﾇﾈﾉﾊﾋﾌﾍﾎﾏﾐﾑﾒﾓﾔﾕﾖﾗﾘﾙﾚﾛﾜﾝ0123456789:･+-=.";
const trail = 0.55;

export const scene = {
    apiVersion: 1,
    id: "matrix",
    label: "Matrix",
    fps: 6,
    glyphStyle: "mirrored-kana",
    draw({ cols, rows, elapsedSeconds, seed }, put) {
        const random = seededRandom(seed);
        const cycle = rows * (1 + trail);
        const time = Math.floor(elapsedSeconds * 5);
        for (let x = 0; x < cols; x++) {
            const stream = Math.floor(random() * 0xffffffff);
            const speed = 5 + random() * 8;
            const offset = random() * cycle;
            const head = (offset + elapsedSeconds * speed) % cycle;
            const length = Math.max(2, Math.ceil(rows * (0.34 + random() * 0.31)));

            for (let y = 0; y < rows; y++) {
                const behind = head - y;
                if (behind < 0 || behind >= length)
                    continue;
                const phase = time + (stream & 15);
                const key = (stream ^ Math.imul(y + 1, 0x85ebca6b)
                    ^ Math.imul(Math.floor(phase / (2 + (y % 5))), 0x9e3779b1)) >>> 0;
                const mixed = Math.imul(key ^ (key >>> 16), 0x7feb352d) >>> 0;
                const flicker = (mixed >>> 28) / 16;
                const glow = 1 - behind / length + flicker * 0.20;
                const intensity = behind < 1 || glow >= 0.94 ? 3 : glow >= 0.53 ? 2 : 1;
                put(x, y, characters[mixed % characters.length], intensity);
            }
        }
    }
};
