import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../package/contents/ui" as Ui
import "../package/contents/ui/catalog.mjs" as Catalog

ApplicationWindow {
    title: "ASCII Afterglow"
    width: 960
    height: 640
    minimumWidth: 280
    minimumHeight: 180
    visible: true

    header: ToolBar {
        RowLayout {
            anchors.fill: parent

            ComboBox {
                id: scenePicker
                model: Catalog.choices()
                textRole: "label"
                valueRole: "id"
                Accessible.name: "Scene"
                Layout.fillWidth: true
            }

            ComboBox {
                id: palettePicker
                model: ["Green", "Amber", "Cyan"]
                Accessible.name: "Palette"
            }

            Button {
                id: pause
                text: checked ? "Resume" : "Pause"
                checkable: true
            }
        }
    }

    Ui.Afterglow {
        anchors.fill: parent
        previewMode: true
        mode: scenePicker.currentValue ?? "torus"
        paletteName: palettePicker.currentText.toLowerCase()
        paused: pause.checked
    }
}
