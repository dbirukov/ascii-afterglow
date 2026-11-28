import { scene as torus } from "./scenes/torus.mjs";
import { scene as waves } from "./scenes/waves.mjs";

import { scene as wireCube } from "./scenes/wire-cube.mjs";
import { scene as orbitRings } from "./scenes/orbit-rings.mjs";
import { scene as starField } from "./scenes/star-field.mjs";
import { scene as dunes } from "./scenes/dunes.mjs";
import { scene as rain } from "./scenes/rain.mjs";
import { scene as pendulumTrace } from "./scenes/pendulum-trace.mjs";
import { scene as ripplePool } from "./scenes/ripple-pool.mjs";

import { scene as matrix } from "./scenes/matrix.mjs";

export const scenes = [torus, waves, wireCube, orbitRings, starField, dunes, rain, pendulumTrace, ripplePool, matrix];

export function validate(catalog) {
    const ids = new Set(["quiet-clock"]);
    for (const scene of catalog) {
        if (scene.apiVersion !== 1 || typeof scene.id !== "string"
            || !/^[a-z][a-z0-9]*(?:-[a-z0-9]+)*$/.test(scene.id) || ids.has(scene.id)
            || typeof scene.label !== "string" || !scene.label.trim()
            || !Number.isInteger(scene.fps) || scene.fps < 1 || scene.fps > 6
            || (scene.glyphStyle !== undefined && scene.glyphStyle !== "mirrored-kana")
            || typeof scene.draw !== "function")
            throw new Error("Invalid scene descriptor: " + scene.id);
        ids.add(scene.id);
    }
}

export function choices() {
    return scenes.concat([{ id: "quiet-clock", label: "Quiet clock" }]);
}
