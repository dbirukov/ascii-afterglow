# ASCII Afterglow

A proposed terminal-style screensaver for KDE Plasma 6. A green torus turns on a black field of characters, with the local time and date readable at a glance. Choose a waving surface, another scene, or a quiet clock. The project is currently an implementation plan.

Start with a **Plasma lock-screen wallpaper** in QML and JavaScript. KDE already handles idle locking, authentication and display power. The wallpaper only draws. This delivers animation from the moment KDE shows its lock screen until the display sleeps. Anyone who wants animation *before* their configured lock time would need the separate idle-window approach described in the research.

- [Platform and engine research](docs/research.md) compares KDE integration, terminal and graphical approaches.
- [Visual and rendering specification](docs/design.md) defines ten selectable modes, timing and settings.
- [Scene plugin guide](docs/scene-plugins.md) defines the extension API, compares Lua and JavaScript, and walks through adding a scene.
- [Implementation milestones](docs/plan.md) gives the build order, acceptance gates and recovery paths.
- [Functional and energy tests](docs/validation.md) defines how to qualify a release and report consumption.

The initial target is Plasma 6 on Wayland with Breeze. The design uses the system monospace font and original procedural graphics. No online account, downloaded art or external data feed is required.

Released under the [MIT License](LICENSE).
