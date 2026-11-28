import QtQuick
import QtQuick.Controls
import org.kde.kirigami as Kirigami
import "catalog.mjs" as Catalog

Kirigami.FormLayout {
    id: root

    property var parentLayout
    twinFormLayouts: parentLayout ?? []
    property string cfg_Scene: "torus"
    property string cfg_Palette: "green"
    property string cfg_ClockSource: "host"
    property alias cfg_Animate: animate.checked
    property alias cfg_SmoothAnimation: smooth.checked

    ComboBox {
        Kirigami.FormData.label: qsTr("Scene")
        enabled: animate.checked
        model: Catalog.choices()
        textRole: "label"
        valueRole: "id"
        currentIndex: {
            const index = model.findIndex(entry => entry.id === root.cfg_Scene)
            return index >= 0 ? index : model.length - 1
        }
        onActivated: root.cfg_Scene = currentValue
    }

    ComboBox {
        Kirigami.FormData.label: qsTr("Palette")
        model: [
            { label: qsTr("Green"), value: "green" },
            { label: qsTr("Amber"), value: "amber" },
            { label: qsTr("Pale cyan"), value: "cyan" }
        ]
        textRole: "label"
        valueRole: "value"
        currentIndex: Math.max(0, model.findIndex(entry => entry.value === root.cfg_Palette))
        onActivated: root.cfg_Palette = currentValue
    }

    ComboBox {
        Kirigami.FormData.label: qsTr("Clock")
        model: [
            { label: qsTr("Lock screen"), value: "host" },
            { label: qsTr("Built-in"), value: "built-in" }
        ]
        textRole: "label"
        valueRole: "value"
        currentIndex: Math.max(0, model.findIndex(entry => entry.value === root.cfg_ClockSource))
        onActivated: root.cfg_ClockSource = currentValue
    }

    CheckBox {
        id: animate
        text: qsTr("Enable experimental animation on the lock screen")
    }

    CheckBox {
        id: smooth
        objectName: "smoothAnimation"
        enabled: animate.checked && root.cfg_Scene !== "quiet-clock"
        text: qsTr("Smooth animation (60 fps target)")
    }
}
