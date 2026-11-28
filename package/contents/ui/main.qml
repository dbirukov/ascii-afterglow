import QtQuick
import org.kde.plasma.plasmoid

WallpaperItem {
    id: wallpaper

    Afterglow {
        anchors.fill: parent
        mode: wallpaper.configuration?.Animate === true ? wallpaper.configuration.Scene : "quiet-clock"
        paletteName: wallpaper.configuration?.Palette ?? "green"
        clockSource: wallpaper.configuration?.ClockSource === "built-in" ? "built-in" : "host"
    }
}
