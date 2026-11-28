const turn = 2 * Math.PI;

export const scene = {
    apiVersion: 1,
    id: "orbit-rings",
    label: "Orbit rings",
    fps: 4,
    draw(frame, put) {
        const { cols, rows, elapsedSeconds, cellAspect } = frame;
        const centerX = (cols - 1) / 2;
        const centerY = (rows - 1) / 2;
        const span = Math.min((cols - 1) * cellAspect, rows - 1);
        const samples = 4 * Math.max(cols, rows);
        for (let ring = 0; ring < 3; ring++) {
            const radius = span * (0.29 + ring * 0.08);
            const rotation = ring * 1.1 + elapsedSeconds * (0.16 + ring * 0.09);
            const incline = 0.32 + 0.16 * Math.sin(elapsedSeconds * (0.38 + ring * 0.11) + ring);
            const cosRotation = Math.cos(rotation);
            const sinRotation = Math.sin(rotation);
            for (let sample = 0; sample < samples; sample++) {
                const phase = turn * sample / samples;
                const along = Math.cos(phase) * radius;
                const across = Math.sin(phase) * radius * incline;
                const x = Math.round(centerX + (along * cosRotation - across * sinRotation) / cellAspect);
                const y = Math.round(centerY + along * sinRotation + across * cosRotation);
                const glyph = phase < Math.PI ? "." : "+";
                put(x, y, glyph);
            }
        }
    }
};
