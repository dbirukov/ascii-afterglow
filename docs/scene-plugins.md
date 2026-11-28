# Scene plugins

Use one JavaScript ES module per animated scene. Ship reviewed modules inside the Plasma wallpaper package. A contributor can add a scene without changing the renderer, settings UI, scheduler or clock. A user installing the wallpaper receives the registered scenes in its chooser. For a personal scene, the v1 installation unit is a locally rebuilt wallpaper package. Independently installed community packs would be a separate feature.

## Why this extension model

| Option | Author experience | Fit for the KDE edition |
|---|---|---|
| Packaged JavaScript modules | Write one drawing function, register it and run the common preview. | Recommended. Qt supports importing ES modules from QML. The same implementation runs in the preview and the wallpaper. [Qt JavaScript imports](https://doc.qt.io/qt-6/qtqml-javascript-imports.html) |
| QML components | Design a component tree and animate its properties. | Convenient for UI, but lets each scene allocate visual objects and start timers. The shared ASCII grid and frame budget would depend on every author following the same rules. |
| Embedded Lua | Write small scripts against a custom drawing API. | Worth revisiting if a second host needs to run the same procedural plugins. The KDE edition would need an interpreter and bridge, with packaging, lifetime and resource limits to maintain. Embedding alone provides no isolation guarantee. [Lua embedding API](https://www.lua.org/manual/5.4/manual.html#4) |
| Data-only scene packs | Supply parameters or a bounded list of drawing primitives. | Best candidate for later independent installation. Easy to validate before use, but new algorithms require new host primitives. Start this work when there are actual scenes that fit the format. |

## Version 1 drawing contract

Place modules under `package/contents/ui/scenes/`. The parent directory’s `catalog.mjs` imports each named module using a literal relative path and lists its exported descriptor. Both chooser and preview consume this catalog. Persist the stable ID in settings. Labels can change; published IDs stay stable. Reserve `quiet-clock` for the built-in fallback, which requires no scene code.

Each module exports `scene` with integer `apiVersion: 1`, unique lowercase hyphenated ID, display label, integer `fps` from 1 through 6, and `draw(frame, put)`. The host may lower the frame rate. The frame exposes integer `cols`, `rows`, unsigned 32-bit `seed`, nonnegative active `elapsedSeconds`, and `cellAspect` (glyph width divided by line height). The host supplies the drawable area. The built-in clock is drawn over the canvas with a black backing. The module calculates a complete frame from these values. Scene time skips missed updates while visible and freezes during suspension.

The host starts with a blank buffer. A synchronous `put(x, y, glyph, intensity = 3)` writes one printable ASCII character at integer grid coordinates starting at the top left. Ignore out-of-bounds writes. The optional intensity is an integer from 1 (dim) through 3 (full palette color). Three-argument calls keep their original appearance. A descriptor may opt into `glyphStyle: "mirrored-kana"` to also accept one half-width katakana glyph (U+FF65–U+FF9D) per cell and mirror the artwork horizontally. The host uses a fixed-pitch Japanese font for that style. Invalid glyphs, coordinates or intensities are contract errors. Last write to a cell wins. The host owns buffer reuse, row comparison, screen presentation and palette. A scene may use bounded scratch storage private to a draw call. Never retain frame arguments or mutable module-level scene state across outputs.

### Example author workflow

This illustrative module sweeps a single star across the middle row once every eight seconds.

```js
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
```

1. Save the module as `scenes/star-sweep.mjs`. Import its descriptor in the catalog and append it to the ordered list. Do not edit the bundled modes to try the example.
2. Add a golden grid test. A 5 × 3 frame at four seconds has a single star at (2, 1). Run the same fixture twice and interleave draws at two output sizes to catch shared state.
3. Run `qml preview/Main.qml`, select the scene, resize it and suspend/resume. Check visible cadence and sleeping-output callbacks using the same protocol as a bundled scene.
4. Increase the package version, run `./scripts/package.sh`, and install or upgrade the resulting ZIP in a disposable profile using the [install instructions](../README.md#install-on-plasma-6), select the new entry, relock, and verify that the selection survives restart.

## Failure and trust boundaries

Validate catalog IDs, API versions, labels, rates and callable exports during tests and package assembly. Fail the build on duplicates or broken imports. Static imports can fail before the catalog runs, so load the exact assembled package in a smoke test. For a stale selected ID or an exception during draw, clear the partial frame, disable that scene for the current view and show the host clock. Log at most once per failure. Quiet mode must also work when the built-in clock is selected.

Modules run synchronously inside the greeter process. A caught exception is recoverable; a non-returning function can freeze the host. Only include reviewed, bounded code in the package. Configuration selects IDs from the catalog and cannot supply script paths or URLs. For a future drop-in feature, first prototype a data-only format with bounded input sizes and operation counts. Consider an isolated worker only if community scenes require arbitrary code, and measure its wakeups and transport overhead before adopting it.
