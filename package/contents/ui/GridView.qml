pragma ComponentBehavior: Bound
import QtQuick
import "grid.mjs" as Grid

Item {
    id: root

    property color foreground: "#64B878"
    property bool fillViewport: false
    property bool mirroredKana: false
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
            const shades = result.shades[row]
            if (row >= lines.count)
                lines.append({ glyphs: line, shades })
            else if (lines.get(row).glyphs !== line || lines.get(row).shades !== shades)
                lines.set(row, { glyphs: line, shades })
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
        font.family: root.mirroredKana ? "Noto Sans Mono CJK JP" : root.fontFamily
        font.pixelSize: Math.max(8, Math.floor(Math.min(root.width / 59, root.height / 48)))
        font.kerning: false
        font.features: { "liga": 0, "clig": 0, "calt": 0 }
    }

    ListModel { id: lines }

    component Ink: Text {
        anchors.fill: parent
        verticalAlignment: root.fillViewport ? Text.AlignVCenter : Text.AlignTop
        color: root.mirroredKana ? Qt.darker(root.foreground, 1.12) : root.foreground
        style: root.mirroredKana ? Text.Outline : Text.Normal
        styleColor: Qt.rgba(root.foreground.r, root.foreground.g, root.foreground.b, 0.20)
        font: root.renderFont
        textFormat: Text.PlainText
        wrapMode: Text.NoWrap
    }

    Column {
        id: artwork
        anchors.centerIn: parent
        // Linear filtering softens the lower-resolution layer when it is enlarged.
        // Qt's software layer can clip transformed text at fractional display scales.
        layer.enabled: root.mirroredKana && GraphicsInfo.api !== GraphicsInfo.Software
        layer.smooth: true
        layer.textureSize: Qt.size(Math.max(1, Math.ceil(width / 2)), Math.max(1, Math.ceil(height / 2)))
        transform: Scale {
            origin.x: artwork.width / 2
            xScale: root.mirroredKana ? -1 : 1
        }

        Repeater {
            model: lines
            Item {
                id: row
                required property string glyphs
                required property string shades
                width: root.fillViewport ? root.width : bright.implicitWidth
                height: root.rowPitch

                Ink {
                    id: bright
                    text: row.shades ? Grid.shadeLayer(row.glyphs, row.shades, "3") : row.glyphs
                }

                Loader {
                    anchors.fill: parent
                    active: row.shades.length > 0
                    sourceComponent: Item {
                        Ink {
                            opacity: 0.65
                            text: Grid.shadeLayer(row.glyphs, row.shades, "2")
                        }

                        Ink {
                            opacity: 0.35
                            text: Grid.shadeLayer(row.glyphs, row.shades, "1")
                        }
                    }
                }
            }
        }
    }
}
