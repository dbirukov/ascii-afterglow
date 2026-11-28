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
        tick(now, fps, force = false) {
            if (previous !== null) {
                const delta = now - previous;
                // QML provides wall time here. Bound discontinuities from time corrections.
                elapsed += delta >= 0 && delta <= remaining + 2000 ? delta : remaining;
            }

            const period = fps ? 1000 / fps : Infinity;
            const draw = fps > 0 && (force || previous === null || elapsed >= sceneDue);
            if (draw)
                sceneDue = elapsed + period;
            const minuteIndex = Math.floor(now / minute);
            const clock = force || previous === null || minuteIndex !== minuteSeen;
            minuteSeen = minuteIndex;
            previous = now;
            remaining = Math.max(1, Math.ceil(Math.min(sceneDue - elapsed, minute - now % minute)));
            if (!fps)
                remaining = minute - now % minute;
            return { draw, clock, elapsedSeconds: elapsed / 1000, delay: remaining };
        }
    };
}
