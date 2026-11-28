import QtQuick
import org.kde.plasma.plasmoid

WallpaperItem {
    Afterglow {
        anchors.fill: parent
        clockSource: "host"
    }
}
