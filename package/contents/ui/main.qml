import QtQuick
import org.kde.plasma.plasmoid

WallpaperItem {
    Rectangle {
        anchors.fill: parent
        color: "black"

        Text {
            anchors.centerIn: parent
            color: "#64B878"
            font.family: "monospace"
            text: "[ ASCII AFTERGLOW ]"
            Component.onCompleted: console.info("ASCII Afterglow wallpaper loaded")
        }
    }
}
