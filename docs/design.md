# What the user sees

Default to a rotating torus, black background, muted green (#64B878), and local 24-hour time with a date underneath (HH:mm and yyyy-MM-dd). Offer amber (#DBAD62) and pale cyan (#81BFBF). Use one foreground color per scene and encode brightness through the glyph ramp. Respect reduced motion through a directly selectable clock-only mode. No flashing transitions.

Prefer the stock lock-screen clock when Breeze shows both fields throughout the idle presentation. Verify this visually on the target version. Provide a clock-source setting (host or built-in) for other layouts and for standalone preview. Built-in text occupies a reserved corner outside the art and shifts between safe positions every five minutes. Check both layouts with the centered authentication prompt visible. Never read input or bind to authentication objects.

| Selectable mode | Construction | Proposed updates/s |
|---|---|---:|
| Torus | Sample two circles parametrically, rotate, project, depth-test and map normal/light dot product to glyph density. | 6 |
| Waves | Sample two crossing sine waves on a rectangular mesh, project obliquely and draw ridgelines. | 6 |
| Wire cube | Rotate eight vertices, clip and rasterize twelve edges. | 6 |
| Orbit rings | Project three inclined rings at differing angular speeds. | 4 |
| Star field | Advance a fixed seeded point pool in depth and wrap near points. | 4 |
| Dunes | Shift a handful of layered sine contours horizontally. | 3 |
| Rain | Move sparse columns of printable characters with fixed-length trails. | 4 |
| Pendulum trace | Sample a two-frequency Lissajous curve with a bounded fading tail. | 4 |
| Ripple pool | Expand concentric contours from two seeded origins. | 4 |
| Quiet clock | Show time and date over black. | Minute boundaries only |

Package each animated mode as a [v1 scene plugin](scene-plugins.md). The host supplies quiet clock directly. Implement torus, waves and quiet clock first. Use one configured scene per lock session. Read settings from package configuration. Unknown mode selects quiet clock, unknown color selects green. Changing mode clears the previous buffer. No unbounded particle histories, downloaded fonts or continuous shader effects.

**Frame contract.** Pure scene functions take grid size, elapsed phase and seed, then fill a reusable row-major buffer with printable ASCII. Clip before indexing and before projecting points near the camera. Use measured cell width/height to correct aspect ratio. Start at a maximum 96 columns × 40 rows per output, scale the font to fit, and reserve a text margin. Shrink the grid or drop art before clipping the clock. Compare row strings and update changed rows only. Render as plain text, disable wrapping and ligatures where supported, and avoid per-character QML objects.

**Scheduling.** Use one deadline scheduler per view. Dispatch only when scene or clock content is due, skip missed frames and recompute wall time after resume. Scene time advances independently of local clock changes. Stop the scheduler when the host destroys or reliably suspends a view. Test whether the greeter exposes a usable off-state on the supported release. If it does not, try presentation-driven scheduling and measure actual off-screen callbacks. Gate animated release on the result. Finite animation bursts can bound wasted work but do not prove off-state quiescence.
