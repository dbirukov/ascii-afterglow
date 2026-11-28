pragma ComponentBehavior: Bound
import QtQuick
import "grid.mjs" as Grid

Item {
    id: root

    property color foreground: "#64B878"
    property bool fillViewport: false
    property string fontFamily: "monospace"
    readonly property int cols: Math.max(0, Math.min(96, Math.floor(width / metrics.advanceWidth("M"))))
    readonly property int rows: Math.max(0, Math.min(40, Math.floor(height / metrics.lineSpacing)))
    readonly property real columnPitch: fillViewport && cols > 0 ? width / cols : metrics.advanceWidth("M")
    readonly property real rowPitch: fillViewport && rows > 0 ? height / rows : metrics.lineSpacing
    readonly property real cellAspect: columnPitch / rowPitch
    readonly property font renderFont: fillViewport ? Qt.font({
        family: rowFont.font.family,
        pixelSize: rowFont.font.pixelSize,
        kerning: false,
        features: rowFont.font.features,
        letterSpacing: columnPitch - metrics.advanceWidth("M")
    }) : rowFont.font
    readonly property alias rowModel: lines
    property var buffer
    property int bufferCols: 0
    property int bufferRows: 0

    function render(scene, elapsedSeconds, seed) {
        if (!cols || !rows) {
            lines.clear()
            return null
        }
        if (!buffer || bufferCols !== cols || bufferRows !== rows) {
            buffer = Grid.createGrid(cols, rows)
            bufferCols = cols
            bufferRows = rows
        }
        const result = buffer.render(scene, elapsedSeconds, seed, cellAspect)
        if (lines.count > rows)
            lines.remove(rows, lines.count - rows)
        for (let row = 0; row < rows; row++) {
            const line = result.lines[row]
            if (row >= lines.count)
                lines.append({ glyphs: line })
            else if (lines.get(row).glyphs !== line)
                lines.setProperty(row, "glyphs", line)
        }
        return result.failure
    }

    FontMetrics {
        id: metrics
        font: rowFont.font
    }

    Text {
        id: rowFont
        visible: false
        font.family: root.fontFamily
        font.pixelSize: Math.max(8, Math.floor(Math.min(root.width / 59, root.height / 48)))
        font.kerning: false
        font.features: { "liga": 0, "clig": 0, "calt": 0 }
    }

    ListModel { id: lines }

    Column {
        anchors.centerIn: parent
        width: root.fillViewport ? root.width : implicitWidth

        Repeater {
            model: lines
            Text {
                required property string glyphs
                height: root.rowPitch
                verticalAlignment: root.fillViewport ? Text.AlignVCenter : Text.AlignTop
                text: glyphs
                color: root.foreground
                font: root.renderFont
                textFormat: Text.PlainText
                wrapMode: Text.NoWrap
            }
        }
    }
}
