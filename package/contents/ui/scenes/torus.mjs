const ramp = ".,:;irsXA253hMHGS#@";

export function drawTorus(frame, put, reverse = false) {
    const { cols, rows, cellAspect, elapsedSeconds } = frame;
    const depth = new Float64Array(cols * rows).fill(Infinity);
    const shade = new Uint8Array(cols * rows);
    const tilt = elapsedSeconds * 0.61 + 0.7;
    const spin = elapsedSeconds * 0.37;
    const ca = Math.cos(tilt), sa = Math.sin(tilt);
    const cb = Math.cos(spin), sb = Math.sin(spin);
    const scale = Math.min(cols * cellAspect, rows) * 0.67;

    for (let step = 0; step < 72 * 32; step++) {
        const sample = reverse ? 72 * 32 - 1 - step : step;
        const u = Math.floor(sample / 32) * Math.PI / 36;
        const v = (sample % 32) * Math.PI / 16;
        const cu = Math.cos(u), su = Math.sin(u);
        const cv = Math.cos(v), sv = Math.sin(v);
        const radius = 1.1 + 0.48 * cv;
        const x = radius * cu;
        const y = radius * su * ca - 0.48 * sv * sa;
        const z = 4 + radius * su * sa + 0.48 * sv * ca;
        if (z <= 0.25)
            continue;
        const col = Math.floor(cols / 2 + scale * (x * cb - y * sb) / (z * cellAspect));
        const row = Math.floor(rows / 2 + scale * (x * sb + y * cb) / z);
        if (col < 0 || col >= cols || row < 0 || row >= rows)
            continue;
        const ny = cv * su * ca - sv * sa;
        const nz = cv * su * sa + sv * ca;
        const light = -0.45 * (cv * cu * sb + ny * cb) - 0.89 * nz;
        const ink = Math.floor(Math.max(0, light) * (ramp.length - 1));
        const cell = row * cols + col;
        if (z < depth[cell] || (z === depth[cell] && ink > shade[cell])) {
            depth[cell] = z;
            shade[cell] = ink;
        }
    }

    for (let cell = 0; cell < depth.length; cell++) {
        if (depth[cell] !== Infinity)
            put(cell % cols, Math.floor(cell / cols), ramp[shade[cell]]);
    }
}

export const scene = { apiVersion: 1, id: "torus", label: "Torus", fps: 6, draw: drawTorus };
