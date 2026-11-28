import QtQuick
import org.kde.plasma.plasmoid

WallpaperItem {
    id: wallpaper

    Afterglow {
        anchors.fill: parent
        mode: wallpaper.configuration?.Animate === true ? wallpaper.configuration.Scene : "quiet-clock"
        sceneFpsOverride: wallpaper.configuration?.SmoothAnimation === true ? 60 : 0
        paletteName: wallpaper.configuration?.Palette ?? "green"
        clockSource: wallpaper.configuration?.ClockSource === "built-in" ? "built-in" : "host"
    }
}
