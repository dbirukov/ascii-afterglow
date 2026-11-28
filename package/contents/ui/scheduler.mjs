const minute = 60000;

export function createScheduler() {
    let elapsed = 0;
    let previous = null;
    let remaining = 0;
    let sceneDue = 0;
    let minuteSeen = null;

    return {
        suspend() {
            previous = null;
        },
        tick(now, fps, force = false, hasClock = true, everyFrame = false) {
            if (previous !== null) {
                const delta = now - previous;
                // QML provides wall time here. Bound discontinuities from time corrections.
                elapsed += delta >= 0 && delta <= remaining + 2000 ? delta : remaining;
            }

            const period = fps ? 1000 / fps : Infinity;
            const draw = fps > 0 && (everyFrame || force || previous === null || elapsed >= sceneDue);
            if (draw) {
                if (everyFrame || force || previous === null)
                    sceneDue = elapsed + period;
                else
                    sceneDue += period * (1 + Math.floor((elapsed - sceneDue) / period));
            }
            const minuteIndex = Math.floor(now / minute);
            const clock = hasClock && (force || previous === null || minuteIndex !== minuteSeen);
            minuteSeen = minuteIndex;
            previous = now;
            const nextScene = fps ? sceneDue - elapsed : Infinity;
            const nextClock = hasClock ? minute - now % minute : Infinity;
            const next = Math.min(nextScene, nextClock);
            remaining = Number.isFinite(next) ? Math.max(1, Math.ceil(next)) : 0;
            return { draw, clock, elapsedSeconds: elapsed / 1000, delay: remaining };
        }
    };
}
