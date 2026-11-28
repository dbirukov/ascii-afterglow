export const scene = {
    apiVersion: 1,
    id: "waves",
    label: "Waves",
    fps: 6,
    draw({ cols, rows, elapsedSeconds, cellAspect }, put) {
        const scale = Math.min(rows, cols * cellAspect);
        const inks = ".-~=+*#";
        for (let band = 0; band < 11; band++) {
            const z = band / 10;
            const width = scale * (0.78 + z * 0.18) / cellAspect;
            for (let sample = 0; sample <= Math.ceil(width); sample++) {
                const x = sample / Math.ceil(width) - 0.5;
                const wave = Math.sin(x * 13 + z * 5 - elapsedSeconds * 2)
                    + 0.55 * Math.sin(z * 9 - x * 8 + elapsedSeconds);
                const col = Math.floor(cols / 2 + x * width + (z - 0.5) * width * 0.13);
                const row = Math.floor(rows / 2 + scale * ((z - 0.5) * 0.46 + wave * 0.065));
                put(col, row, inks[Math.round((wave + 1.55) / 3.1 * (inks.length - 1))]);
            }
        }
    }
};
