export const scene = {
    apiVersion: 1,
    id: "waves",
    label: "Waves",
    fps: 6,
    draw({ cols, rows, elapsedSeconds }, put) {
        const inks = ".-~=+*#";
        for (let band = 0; band < 11; band++) {
            const z = band / 10;
            for (let col = 0; col < cols; col++) {
                const x = (col + 0.5) / cols - 0.5 - (z - 0.5) * 0.13;
                const wave = Math.sin(x * 13 + z * 5 - elapsedSeconds * 2)
                    + 0.55 * Math.sin(z * 9 - x * 8 + elapsedSeconds);
                const row = Math.floor(rows * (0.5 + (z - 0.5) * 0.72 + wave * 0.075));
                put(col, row, inks[Math.round((wave + 1.55) / 3.1 * (inks.length - 1))]);
            }
        }
    }
};
