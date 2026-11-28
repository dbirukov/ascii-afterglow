const ramp = ".,:;irsXA253hMHGS#@";
const turn = 2 * Math.PI;

function sampleCircle(count) {
    return Object.freeze(Array.from({ length: count }, (_, sample) => {
        const angle = sample * turn / count;
        return Object.freeze({ cos: Math.cos(angle), sin: Math.sin(angle) });
    }));
}

const majorSamples = sampleCircle(144);
const tubeSamples = sampleCircle(64);

export function drawTorus(frame, put, reverse = false) {
    const { cols, rows, cellAspect, elapsedSeconds } = frame;
    const depth = new Float64Array(cols * rows).fill(Infinity);
    const shade = new Uint8Array(cols * rows);
    const pitch = elapsedSeconds * 0.61 + 0.55;
    const yaw = elapsedSeconds * 0.47 + 0.3;
    const roll = elapsedSeconds * 0.28;
    const cosPitch = Math.cos(pitch), sinPitch = Math.sin(pitch);
    const cosYaw = Math.cos(yaw), sinYaw = Math.sin(yaw);
    const cosRoll = Math.cos(roll), sinRoll = Math.sin(roll);
    const scale = Math.min(cols * cellAspect, rows) * 1.22;

    // Rotate the tube axis once, then rotate each radial direction in the same basis.
    const axisX = cosPitch * sinYaw * cosRoll + sinPitch * sinRoll;
    const axisY = cosPitch * sinYaw * sinRoll - sinPitch * cosRoll;
    const axisZ = cosPitch * cosYaw;
    for (let major = 0; major < majorSamples.length; major++) {
        const { cos: cosU, sin: sinU } = majorSamples[reverse ? majorSamples.length - 1 - major : major];
        const tiltedX = cosU * cosYaw + sinU * sinPitch * sinYaw;
        const tiltedY = sinU * cosPitch;
        const radialX = tiltedX * cosRoll - tiltedY * sinRoll;
        const radialY = tiltedX * sinRoll + tiltedY * cosRoll;
        const radialZ = sinU * sinPitch * cosYaw - cosU * sinYaw;

        for (let tube = 0; tube < tubeSamples.length; tube++) {
            const { cos: cosV, sin: sinV } = tubeSamples[reverse ? tubeSamples.length - 1 - tube : tube];
            const radius = 1.1 + 0.48 * cosV;
            const height = 0.48 * sinV;
            const x = radius * radialX + height * axisX;
            const y = radius * radialY + height * axisY;
            const z = 4.5 + radius * radialZ + height * axisZ;
            const col = Math.floor(cols / 2 + scale * x / (z * cellAspect));
            const row = Math.floor(rows / 2 + scale * y / z);
            if (col < 0 || col >= cols || row < 0 || row >= rows)
                continue;

            const nx = cosV * radialX + sinV * axisX;
            const ny = cosV * radialY + sinV * axisY;
            const nz = cosV * radialZ + sinV * axisZ;
            const light = Math.max(0, -0.30 * nx - 0.46 * ny - 0.83 * nz);
            const ink = Math.round((0.08 + 0.92 * light) * (ramp.length - 1));
            const cell = row * cols + col;
            if (z < depth[cell] || (z === depth[cell] && ink > shade[cell])) {
                depth[cell] = z;
                shade[cell] = ink;
            }
        }
    }

    for (let cell = 0; cell < depth.length; cell++) {
        if (depth[cell] !== Infinity)
            put(cell % cols, Math.floor(cell / cols), ramp[shade[cell]]);
    }
}

export const scene = { apiVersion: 1, id: "torus", label: "Torus", fps: 6, draw: drawTorus };
