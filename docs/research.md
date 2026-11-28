# Choosing a host and renderer

A screensaver has three jobs that can belong to different processes. Something observes inactivity, something draws, and a trusted locker controls access when the session is locked. On KDE, the cheapest integration to maintain is to give the project only the drawing job. Actual energy cost needs measurement.

| Host | How activation works | Where it fits |
|---|---|---|
| Plasma lock wallpaper | Select the package in Screen Locking appearance. KDE activates it with the greeter on idle lock or manual lock. | First choice for Plasma Wayland. Works to the user's existing lock schedule. The host also owns any overlaid clock and input prompt. |
| Standalone pre-lock window | A session process subscribes to KIdleTime thresholds and resume events, opens a fullscreen window, dismisses on activity and yields when the real locker appears. | Worth a separate project phase if the user wants art during an unlocked idle interval. Prove multi-output placement, fullscreen inhibition, focus and lock transitions on the target compositor. |
| Traditional X11 saver | An X11 saver framework launches a drawing program for its supplied window. | Possible X11-specific port. Requires a separate host adapter and an explicit choice of session locker. |
| Real terminal | Run an animation directly in an interactive terminal. Resize from terminal dimensions and restore the terminal on exit. | Easiest portable manual preview. Automatic activation and desktop coverage still need a host. |

KDE's greeter loads the configured Plasma/Wallpaper package, instantiates it for a screen view and places it behind the unlock UI. The greeter source also creates its own authentication objects. Record the installed version before depending on particular lifecycle signals. Local package inspection on Plasma 6.6.6 confirmed the metadata structure and the WallpaperItem root used by the solid-color wallpaper. Live lock-screen selection remains the first prototype gate. [KDE greeter source](https://github.com/KDE/kscreenlocker/blob/v6.6.6/greeter/greeterapp.cpp) · [KDE theme and plugin types](https://develop.kde.org/docs/plasma/) · [KIdleTime API](https://api.kde.org/kidletime.html)

| Stack | Rendering path | Decision |
|---|---|---|
| QML + plain JavaScript | Project geometry into a small character grid. Give Qt Quick a plain monospace string per changed row. | Start here. Loads in the existing host, with no daemon or compiled plugin. Benchmark text layout and allocation. |
| QML Canvas | Paint into a bounded image, then scale. | Useful A/B alternative if row layout dominates. Full-output animated canvases incur image upload costs on accelerated backends. |
| C++ / Qt Quick scene graph | Batch glyph quads against a font atlas. | Consider only after profiling. Adds native packaging, graphics-backend tests and a plugin loaded inside the greeter. |
| Go + tcell | Write changed cells to a real terminal. | Best Go choice for a terminal edition. Include the terminal emulator in any energy comparison. Connecting it to a KDE wallpaper would add a process and transport. |
| Go + Ebitengine | Render glyph sprites into a fullscreen game window. | Attractive for a standalone edition. Its default update and presentation cadence suits games. Measure both independently before treating a tick cap as a power saving. |

Sources for renderer behavior and interfaces include the [Qt scene graph](https://doc.qt.io/qt-6/qtquick-visualcanvas-scenegraph.html), [Qt Canvas](https://doc.qt.io/qt-6/qml-qtquick-canvas.html), [tcell project](https://github.com/gdamore/tcell) and [Ebitengine game loop](https://ebitengine.org/en/documents/cheatsheet.html).

For the choice between JavaScript, QML components, embedded Lua and data-only extensions, see the [scene plugin decision](scene-plugins.md).

Black suits the visual design. On an LCD the backlight can remain on at the same brightness. An OLED's response depends on illuminated area and intensity. Preserve the normal display-off deadline on both. A quiet CPU alone cannot establish whole-system savings.
