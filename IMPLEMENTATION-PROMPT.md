# Implement ASCII Afterglow

Implement the KDE Plasma 6 Wayland ASCII screensaver in [dbirukov/ascii-afterglow](https://github.com/dbirukov/ascii-afterglow). Reuse the existing checkout when available. For a fresh workspace, run:

```sh
git clone https://github.com/dbirukov/ascii-afterglow.git
cd ascii-afterglow
```

Confirm the repository root and origin, inspect the current branch and working tree, and read applicable AGENTS.md instructions. Resume from the latest verified milestone if implementation is already underway.

Read README.md, docs/research.md, docs/design.md, docs/scene-plugins.md, docs/plan.md, docs/validation.md and LICENSE. The design and implementation plan are approved starting points. Deliver a working, installable wallpaper package, standalone preview, automated tests and accurate user instructions. Carry the work through implementation and verification in this session. Use the six milestones and their exit tests to sequence the work.

1. Prove the host first. Build the smallest selectable Plasma/Wallpaper package. Exercise the greeter in an isolated graphical session when available. Establish what happens to per-output rendering during display-off, wake and unlock. Preserve the active user's lock screen, clipboard and power settings.
2. Build the bounded ASCII grid, shared scheduler and v1 JavaScript scene catalog. Follow the documented draw contract. Use the same modules in preview and wallpaper. The host owns the clock, palette, scheduling and quiet-clock fallback. Test the extension workflow with a fixture plugin.
3. Deliver torus, waves and quiet clock as a vertical slice. Check appearance, time/date, resize, prompt coexistence, and energy behavior before tuning defaults or expanding the catalog. Then finish all ten documented modes and persistent settings. Keep the KDE implementation in QML/JavaScript unless measured evidence justifies revisiting the decision.
4. Run the documented functional and power protocols wherever the environment supports them. Record exact commands, tested versions, results and limitations. A preview or low process CPU reading cannot establish physical monitor sleep or whole-system power. If isolated graphical access, hardware or counters are unavailable, finish independent implementation and automated checks, then provide a reproducible operator test for each outstanding release gate. Mark the affected claims unverified.
5. Test installation, upgrade, restore and removal from the packaged artifact in a disposable profile. Update the README with actual prerequisites, preview/test commands, lock-screen selection and scene-author instructions. Keep original code and assets compatible with the existing MIT license. Review the final project files and artifact for personal information, credentials and unrelated workspace content.

You may delegate when it improves the result. Follow the session's AGENTS.md model mapping. Use spark-scout for bounded read-only source inventory, visual-scout for rendered UI inspection, fast-dev for isolated edits with exclusive file ownership, and architect for a consequential design or lifecycle review when the coordinator is not already running the deep profile. Give fresh workers compact context, a pinned input and explicit checks. Keep shared contracts and integration with the coordinator. A useful split after the grid API stabilizes is independent scene families and their fixtures.

## Commit as work progresses

Read the existing commit history and preserve user changes. After each coherent, verified slice, review the diff, stage explicit project paths, inspect the staged diff and commit locally before starting the next slice. Keep each behavior change with its tests. The coordinator owns staging and commits when agents share the checkout.

Use this sequence as a guide, adapting boundaries to actual progress:

- Package discovery and a minimal wallpaper.
- Grid, scheduler and scene contract with fixtures.
- Preview and the first usable torus, waves and clock slice.
- Additional scene families in independently testable groups.
- Persistent settings and lifecycle fixes with regression coverage.
- Release packaging, operator docs and measured qualification results.

Use short imperative subjects describing what landed. Keep unavailable hardware checks visible in the handoff. At completion review the ordered log and working tree, and report commit hashes with their verified scope. Preserve the published history. Keep implementation commits local unless the user requests a push or pull request.

At handoff, identify the installable artifact, give copyable preview/install/test commands, summarize the checks actually passed and list any remaining hardware gates. Make any deviation from the approved plugin contract or power targets explicit.
