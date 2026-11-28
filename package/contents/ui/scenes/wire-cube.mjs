export const scene = {
    apiVersion: 1,
    id: "wire-cube",
    label: "Wire cube",
    fps: 6,
    draw(frame, put) {
        const { cols, rows, elapsedSeconds, cellAspect } = frame;
        const centerX = (cols - 1) / 2;
        const centerY = (rows - 1) / 2;
        const scale = 1.28 * Math.min((cols - 1) * cellAspect, rows - 1);
        const pitch = elapsedSeconds * 0.43 + 0.4;
        const yaw = elapsedSeconds * 0.61 + 0.6;
        const cosPitch = Math.cos(pitch);
        const sinPitch = Math.sin(pitch);
        const cosYaw = Math.cos(yaw);
        const sinYaw = Math.sin(yaw);
        const vertices = [];
        for (let index = 0; index < 8; index++) {
            const x = index & 1 ? 1 : -1;
            const y = index & 2 ? 1 : -1;
            const z = index & 4 ? 1 : -1;
            const tiltedY = y * cosPitch - z * sinPitch;
            const tiltedZ = y * sinPitch + z * cosPitch;
            const depth = tiltedZ * cosYaw - x * sinYaw;
            const perspective = scale / (5 - depth);
            vertices.push({
                x: centerX + (x * cosYaw + tiltedZ * sinYaw) * perspective / cellAspect,
                y: centerY + tiltedY * perspective,
                depth
            });
        }

        const edges = [];
        for (let from = 0; from < vertices.length; from++) {
            // Flipping one unset bit changes one axis and visits each edge once.
            for (let axis = 1; axis <= 4; axis *= 2) {
                if (from & axis)
                    continue;
                const start = vertices[from];
                const end = vertices[from | axis];
                edges.push({ start, end, depth: (start.depth + end.depth) / 2 });
            }
        }

        edges.sort((a, b) => a.depth - b.depth);
        for (const { start, end, depth } of edges) {
            const dx = end.x - start.x;
            const dy = end.y - start.y;
            const steps = Math.max(1, Math.ceil(Math.max(Math.abs(dx), Math.abs(dy))));
            const glyph = depth > 0.4 ? "#" : depth > -0.4 ? "+" : ".";
            for (let step = 0; step <= steps; step++) {
                const x = Math.round(start.x + dx * step / steps);
                const y = Math.round(start.y + dy * step / steps);
                if (x >= 0 && x < cols && y >= 0 && y < rows)
                    put(x, y, glyph);
            }
        }
    }
};
