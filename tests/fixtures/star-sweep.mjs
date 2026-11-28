export const scene = {
    apiVersion: 1,
    id: "star-sweep",
    label: "Star sweep",
    fps: 3,
    draw(frame, put) {
        const fraction = (frame.elapsedSeconds % 8) / 8;
        put(Math.floor(fraction * frame.cols), Math.floor(frame.rows / 2), "*");
    }
};
