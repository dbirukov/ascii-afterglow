# Implementation sequence

Each row includes the failure mode identified in independent architectural review and the evidence required to advance. Steps 1–3 produce the first usable vertical slice. Run the energy experiment on that slice before investing in the other scenes.

| Step and build output | Review finding | Exit test or decision |
|---|---|---|
| 1. Package a distinctive static test pattern. Use package/metadata.json with KPackageStructure Plasma/Wallpaper and KPlugin.Id local.asciiafterglow, plus contents/ui/main.qml rooted at WallpaperItem. Add temporary per-view update counters and a timed test pattern. | The greeter can create a view per output and touch clipboard selections even in a test session. Preview cannot establish lock behavior. | Use a disposable Plasma account/session with separate config and clipboard. Prove chooser selection, manual and idle lock, keyboard unlock, sleep/wake, per-output stop and restoration. Record exact package versions. If suspension fails, resolve scheduling before expanding animation. |
| 2. Implement GridView.qml, an explicit catalog.mjs and the [v1 scene module contract](scene-plugins.md). Smoke-test a module import on the minimum supported Qt version. Separate pure grid generation from QML sizing and scheduling. Add tests/tst_grid.qml with Qt Quick Test. | Text auto-detection, cell aspect and fractional scaling can distort a mathematically correct frame. | Set Text.PlainText and Text.NoWrap. Reuse row delegates. Compare literal punctuation, seeded grids and rendered proportions at 100% and 150%. Verify maximum grid size at 4K. |
| 3. Deliver torus, waves, quiet clock and a standalone QML preview harness. | Depth order, time rollover and duplicated host text are visible only under specific conditions. | Snapshot two phases per scene and reverse torus sampling order to check depth handling with a defined tie rule. Test midnight and wake. Capture the idle and prompt layouts on Breeze. Run paired power pilot before selecting renderer or defaults. |
| 4. Add the remaining seven modes as separately registered modules and settings in contents/config/main.xml and contents/ui/config.qml. | The chooser may persist settings differently from the preview. Timers or old cells may survive a switch. | Round-trip each option through apply, close, reopen and relock. Exercise invalid settings, small sizes, repeat switching and hotplug. Each output owns at most one scheduler. |
| 5. Qualify on real Plasma Wayland hardware. | Process-only measurements miss compositor, GPU and display energy. Invisible items may still execute timers. | Complete the functional matrix and paired power protocol. Tune grid size or cadence and repeat if over budget. Narrow the support claim if hardware coverage is incomplete. |
| 6. Assemble a versioned package and public source tree. | Borrowed demo code and machine-specific evidence can invalidate an otherwise publishable release. | Use original scene math implementations, the system font and the included MIT license. Review third-party rights before adding assets. Install, upgrade, restore and uninstall the exact archive in a fresh profile. Record tested environments, measured results and outstanding coverage. |

## Operator walkthrough for the future package

In the disposable Plasma session, run these commands from the project root after step 1 creates package/. Save the name of the previous lock-screen appearance first.

```sh
kpackagetool6 --type Plasma/Wallpaper --install ./package
kpackagetool6 --type Plasma/Wallpaper --show local.asciiafterglow
```

Open System Settings, search for Screen Locking, then open its appearance settings and choose ASCII Afterglow. Apply, lock the test session, wait for the prompt to fade, wake the prompt and unlock. Repeat using the configured idle timeout. Keep KDE's existing authentication, grace and power settings under user control. For an upgrade use the same package ID with an increased version and the upgrade command. Restore the previous wallpaper in settings before removal.

```sh
kpackagetool6 --type Plasma/Wallpaper --upgrade ./package
kpackagetool6 --type Plasma/Wallpaper --remove local.asciiafterglow
```

For publication, export only this project's directory into a clean repository. Inspect the complete staged file list, diff, archive contents and any history being pushed for home paths, screenshots of real accounts, credentials, hardware identifiers and unrelated files. Keep raw profiler output outside the release. Document provenance from the first commit.
