# ASCII Afterglow 0.2.0 qualification

Tests ran on Ubuntu 26.04 with Qt 6.10.2, Plasma Workspace and KWin 6.6.6, KScreenLocker 6.6.5, Breeze, Node.js 24.8.0 and Qt Quick's software backend for offscreen tests. Graphical greeter tests used KWin's virtual Wayland backend and a private D-Bus session, with temporary XDG paths. The active desktop's lock screen, clipboard and power settings were outside the test.

## Results

| Check | Result |
|---|---|
| Qt Quick Test and QML lint | 30 Qt test results passed at default and 150% scaling. The suite covers all nine animated plugins, the author fixture, deterministic interleaving, printable cells, clipped writes, the 4K grid cap, golden rows, reverse torus depth sampling, leap-day midnight, deadline skipping, preview pause/hide and wake, fallback and 100 scene/palette switches. The settings component passed default, selection and stale-value checks. Lint passed with Plasma and Kirigami imports. |
| Standalone preview | The Qt 6 QML launcher loaded the actual preview without QML errors. Offscreen captures of the shared renderer showed legible and unclipped clock text with torus at 100% and waves at 150%. |
| KDE loader and persisted settings | A Plasma/Wallpaper install was discovered and loaded by Breeze offscreen. In a diagnostic profile, the greeter restarted with three configurations: default host clock (0 callbacks and 0 frames at 550 ms), Waves/Amber/Built-in (3 callbacks and 4 frames), and a stale scene ID (0 callbacks and 0 frames at 550 ms). Settings were written with KConfig commands and read by the greeter. Interactive apply/reopen remains to be checked. |
| Virtual Wayland and display-off pilot | Both 1280×720 virtual outputs instantiated a view. Both remained visible to QML. After a virtual `kscreen-doctor --dpms off` request, each gained 32 callbacks over three two-second samples, and `frameSwapped` continued. This rules out using those signals alone on this virtual configuration to enforce the zero-callback gate. Physical outputs were unavailable to the isolated session. |
| Exact ZIP lifecycle | The archive installed cleanly, loaded in Breeze, upgraded from the 0.1.0 prototype and preserved the saved KConfig bytes. The stock solid-color wallpaper loaded after restoration and again after removing ASCII Afterglow. KPackage and the greeter ran against a temporary profile. |
| Energy and physical behavior | Whole-device and CPU-package power were unmeasured. The RAPL energy counter was unreadable and there was no system battery or external meter available. The ≤1 W and ≤2% paired budgets, physical off/wake, mixed DPI, hotplug/lid, idle lock, prompt coexistence and PAM unlock remain hardware gates. |

The wallpaper defaults to animation off, with torus stored as the preselected scene. Host-clock quiet mode starts no project timer. Experimental animation and the built-in quiet clock use Qt window visibility when available. Scene phase pauses when that view is explicitly suspended. Qt's QML scheduler uses wall time to estimate time between callbacks and bounds large discontinuities. Small clock corrections can shift the phase until a monotonic time source is available. The scene API is unchanged.

## Reproduce the local checks

Run from the checkout root with the Qt 6 tools on PATH. The ZIP test uses KPackage, KConfig CLI tools, the installed Breeze greeter, `dbus-run-session`, `timeout` and Unzip. Set `GREETER` if the distro installs the executable elsewhere.

```sh
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software qmltestrunner -input tests
QT_SCALE_FACTOR=1.5 QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software qmltestrunner -input tests
qmllint package/contents/ui/*.qml preview/Main.qml
./scripts/package.sh
unzip -t dist/ascii-afterglow-0.2.0.zip
git archive --format=zip --output=/tmp/ascii-afterglow-prototype.zip 925798f:package
./scripts/check-package.sh dist/ascii-afterglow-0.2.0.zip /tmp/ascii-afterglow-prototype.zip
```

The virtual pilot ran the following compositor command inside a fresh profile. Its session script started `kscreenlocker_greet --testing`, requested virtual DPMS off with `kscreen-doctor --dpms off` after four seconds, waited six seconds, then requested on and observed another four seconds. Both real display socket variables were cleared before the launch. The installed test copy sampled the attached QML window, `callbacks`, `frames` and `frameSwapped` every two seconds.

```sh
dbus-run-session -- kwin_wayland --virtual --width 1280 --height 720 --output-count 2 \
  --no-lockscreen --no-global-shortcuts --no-kactivities --exit-with-session "$probe"
```

## Finish qualification on hardware

1. Use a separate Plasma test account and log in to that account on the physical output. Install the ZIP and record the previously selected appearance. Set each scene, palette and clock through **Screen Locking → Appearance**, apply, close and reopen the panel, then lock. Check defaults and recovery with the original appearance. Exercise manual and automatic idle lock, ten lock/unlock cycles, an incorrect password followed by a correct password, and both host and built-in clock with the prompt visible and faded. Verify that sleep and wake follow the test account's configured timeouts.
2. In the test account only, install a separate instrumentation build after adding the following timer inside the `Afterglow` instance in `package/contents/ui/main.qml`. Temporarily give the build a higher version so KPackage can upgrade it. Use a timestamped greeter log, for example `journalctl --user -f -o short-monotonic` if the session routes QML output there. The diagnostic timer reports counts and is not part of the shipped artifact. For instrumented runs, enable `diagnostics: true` on the same instance to see view creation and teardown messages where the host destroys the object normally.
3. Lock with one physical output, let the monitor go to sleep on its normal timer and confirm physical sleep from its indicator or meter. Allow 10 seconds to settle, then compare at least 60 seconds of counter samples. Require zero project callback and frame increments for every sleeping output. Wake and verify current time and no catch-up burst. Repeat with a second output at different scaling, one output asleep, hotplug while locked and lid close/open. Qualify the normal sleep path independently of manual DPMS requests.
4. Restore the uninstrumented build and run the [paired energy protocol](validation.md#energy-experiment) on the physical system. Measure stock black, both quiet configurations and animated scenes with a whole-device meter. Separately record greeter/compositor CPU time and CPU-package energy if available. Publish median, spread and baseline noise with the instrumented quiescence evidence and restore the prior appearance before removal.

```qml
Timer {
    interval: 2000
    repeat: true
    running: true
    onTriggered: console.info("Afterglow sample", parent.Window.window?.screen?.name,
                              parent.running, parent.callbacks, parent.frames)
}
```

Add `import QtQuick.Window` to the instrumented file so the attached window property is available.
