# ASCII Afterglow

ASCII Afterglow is a KDE Plasma 6 lock-screen wallpaper and standalone preview. It draws ten procedural ASCII scenes and a quiet clock using the system monospace font. KDE manages locking, authentication and display power. The wallpaper begins when KDE shows the lock screen.

![Matrix scene with mirrored katakana in green phosphor trails](docs/screenshots/matrix.png)

![Rotating torus drawn with shaded ASCII characters](docs/screenshots/torus.png)

## Install on Plasma 6

Download **ascii-afterglow-0.3.3.zip** from the [0.3.3 release](https://github.com/dbirukov/ascii-afterglow/releases/tag/v0.3.3). Open a terminal in the download directory and leave the ZIP intact. You need Plasma 6, KPackage 6 and the Qt Quick, Plasma and Kirigami QML imports. The project has been tested on Wayland with Breeze.

```sh
kpackagetool6 --type Plasma/Wallpaper --install ./ascii-afterglow-0.3.3.zip
kpackagetool6 --type Plasma/Wallpaper --show local.asciiafterglow
```

In **System Settings → Security & Privacy → Screen Locking → Appearance**, record your previous wallpaper, choose **ASCII Afterglow** and apply. By default it supplies a black backdrop for the lock screen's own clock. For a test session, select **Enable experimental animation on the lock screen**, then choose a scene. Enable **Smooth animation (60 fps target)** for more frequent updates. This may increase power use. Choose green, amber or pale cyan and either the lock-screen clock or the built-in 24-hour clock. The built-in clock adds its own text while KDE still controls the shell's clock and prompt. Try **Quiet clock** for reduced motion.

For a newer version, substitute its ZIP into the upgrade command. To remove ASCII Afterglow, select and apply your previous wallpaper first.

```sh
kpackagetool6 --type Plasma/Wallpaper --upgrade ./ascii-afterglow-0.3.3.zip
kpackagetool6 --type Plasma/Wallpaper --remove local.asciiafterglow
```

## Display power

Lock-screen animation is experimental and disabled by default. In the 0.2.0 qualification run, animation continued after a virtual Wayland output was switched off. Physical display sleep and power consumption still need hardware testing. [Qualification results](docs/qualification-0.2.0.md)

## Matrix glyphs

Matrix uses standard half-width katakana, digits and punctuation flipped horizontally, with slower streams, less frequent glyph changes, and a phosphor-style halo around each glyph. On accelerated Qt Quick backends, a lower-resolution Matrix layer softens the glyphs further. The software backend uses the halo alone. Simon Whiteley described drawing katakana, numerals and punctuation for the 1999 film, then flipping the glyphs for the effect. The scene uses the installed `Noto Sans Mono CJK JP` font (`fonts-noto-cjk` on Ubuntu) and Qt font fallback. [Simon Whiteley’s account at Ausfilm](https://www.ausfilm.com.au/news/20-years-ago-pop-culture-history-was-written-in-australia-with-the-matrix/) · [Whiteley and Justen Marshall interview](https://beforesandafters.com/2019/03/27/secrets-of-the-matrix-code/)

## Preview and test

From a source checkout, run `./scripts/package.sh` with Node.js and Python 3 to build the installable ZIP in `dist/`.

Use the Qt 6 tools `qml`, `qmltestrunner` and `qmllint`. These may be in the Qt 6 bin directory outside PATH. On Ubuntu 26.04, `qml-qt6` provides the preview tool and `qt6-declarative-dev-tools` provides the test runner and linter. The preview needs Qt Quick Controls and Layouts. The configuration test needs Kirigami. Lint also resolves the Plasma QML imports.

```sh
qml preview/Main.qml
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software qmltestrunner -input tests
qmllint package/contents/ui/*.qml preview/Main.qml
```

The preview lets you select all eleven modes, change palette, resize and pause or resume. Scene authors can add a v1 JavaScript module to the catalog and rebuild the package. See the [scene plugin guide](docs/scene-plugins.md) for the contract and a worked example.

Released under the [MIT License](LICENSE).
