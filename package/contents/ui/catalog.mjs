import { scene as torus } from "./scenes/torus.mjs";
import { scene as waves } from "./scenes/waves.mjs";

export const scenes = [torus, waves];

export function validate(catalog) {
    const ids = new Set(["quiet-clock"]);
    for (const scene of catalog) {
        if (scene.apiVersion !== 1 || typeof scene.id !== "string"
            || !/^[a-z][a-z0-9]*(?:-[a-z0-9]+)*$/.test(scene.id) || ids.has(scene.id)
            || typeof scene.label !== "string" || !scene.label.trim()
            || !Number.isInteger(scene.fps) || scene.fps < 1 || scene.fps > 6
            || typeof scene.draw !== "function")
            throw new Error("Invalid scene descriptor: " + scene.id);
        ids.add(scene.id);
    }
}

export function choices() {
    return scenes.concat([{ id: "quiet-clock", label: "Quiet clock" }]);
}
