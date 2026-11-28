import QtQuick
import QtTest

TestCase {
    name: "WallpaperConfiguration"

    function control(root, predicate) {
        if (predicate(root))
            return root
        for (const child of (root.children ?? [])) {
            const found = control(child, predicate)
            if (found)
                return found
        }
        return null
    }

    function test_settings() {
        const page = Qt.createComponent("../package/contents/ui/config.qml")
        compare(page.status, Component.Ready, page.errorString())
        const form = createTemporaryObject(page, this)
        const choose = initial => control(form, item => item.currentValue === initial)
        const scene = choose("torus")
        const palette = choose("green")
        const clock = choose("host")
        verify(scene && palette && clock)
        const smooth = findChild(form, "smoothAnimation")
        verify(smooth)
        compare(form.cfg_SmoothAnimation, false)
        compare(smooth.enabled, false)
        compare(scene.enabled, false)
        form.cfg_Animate = true
        compare(scene.enabled, true)
        compare(smooth.enabled, true)
        smooth.checked = true
        compare(form.cfg_SmoothAnimation, true)
        form.cfg_Scene = "quiet-clock"
        compare(smooth.enabled, false)
        form.cfg_Scene = "torus"
        compare(smooth.enabled, true)
        scene.incrementCurrentIndex()
        scene.activated(scene.currentIndex)
        compare(form.cfg_Scene, "waves")
        form.cfg_Scene = "stale"
        compare(scene.currentValue, "quiet-clock")
        form.cfg_Scene = "rain"
        compare(scene.currentValue, "rain")
        palette.incrementCurrentIndex()
        palette.activated(palette.currentIndex)
        compare(form.cfg_Palette, "amber")
        form.cfg_Palette = "stale"
        compare(palette.currentValue, "green")
        clock.incrementCurrentIndex()
        clock.activated(clock.currentIndex)
        compare(form.cfg_ClockSource, "built-in")
        form.cfg_ClockSource = "host"
        compare(clock.currentValue, "host")
    }
}
