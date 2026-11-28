const turn = 2 * Math.PI;
const ramp = ".:-=+*#";

export const scene = {
    apiVersion: 1,
    id: "orbit-rings",
    label: "Orbit rings",
    fps: 4,
    draw(frame, put) {
        const { cols, rows, elapsedSeconds, cellAspect } = frame;
        const centerX = (cols - 1) / 2;
        const centerY = (rows - 1) / 2;
        const scale = 1.78 * Math.min((cols - 1) * cellAspect, rows - 1);
        const samples = 4 * Math.max(cols, rows);
        const depth = new Float64Array(cols * rows).fill(Infinity);
        for (let ring = 0; ring < 3; ring++) {
            const radius = 0.74 + ring * 0.13;
            const pitch = 0.87 + ring * 0.65 + elapsedSeconds * (0.31 + ring * 0.13);
            const yaw = 0.32 + ring * 0.60 + elapsedSeconds * (0.48 - ring * 0.14);
            const roll = 0.38 + ring * 1.08 + elapsedSeconds * (0.16 + ring * 0.09);
            const cosPitch = Math.cos(pitch), sinPitch = Math.sin(pitch);
            const cosYaw = Math.cos(yaw), sinYaw = Math.sin(yaw);
            const cosRoll = Math.cos(roll), sinRoll = Math.sin(roll);
            for (let sample = 0; sample < samples; sample++) {
                const phase = turn * sample / samples;
                const along = Math.cos(phase) * radius;
                const across = Math.sin(phase) * radius;
                const tiltedX = along * cosYaw + across * sinPitch * sinYaw;
                const tiltedY = across * cosPitch;
                const z = across * sinPitch * cosYaw - along * sinYaw;
                const perspective = scale / (3.8 + z);
                const col = Math.round(centerX + (tiltedX * cosRoll - tiltedY * sinRoll) * perspective / cellAspect);
                const row = Math.round(centerY + (tiltedX * sinRoll + tiltedY * cosRoll) * perspective);
                if (col < 0 || col >= cols || row < 0 || row >= rows)
                    continue;
                const cell = row * cols + col;
                if (z < depth[cell]) {
                    depth[cell] = z;
                    const ink = Math.round((1 - z) * (ramp.length - 1) / 2);
                    put(col, row, ramp[ink]);
                }
            }
        }
    }
};
