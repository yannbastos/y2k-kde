// y2k-kde — botões de variante para o painel (mockup: STEEL SILVER / TOXIC / RED EYE / MILLENNIUM)
// Cada botão roda `fish -c "tema <variante>"`; o destaque segue ~/.local/state/y2k-kde/current.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    property string current: ""
    property bool busy: false

    readonly property var variants: [
        { slug: "steel-silver", label: "STEEL" },
        { slug: "toxic", label: "TOXIC" },
        { slug: "red-eye", label: "RED EYE" },
        { slug: "millennium", label: "MIL" }
    ]

    readonly property string stateCmd: "cat $HOME/.local/state/y2k-kde/current 2>/dev/null"

    Plasma5Support.DataSource {
        id: stateReader
        engine: "executable"
        interval: 3000
        connectedSources: [root.stateCmd]
        onNewData: (source, data) => { root.current = (data["stdout"] || "").trim() }
    }

    Plasma5Support.DataSource {
        id: runner
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source)
            root.busy = false
            stateReader.disconnectSource(root.stateCmd)
            stateReader.connectSource(root.stateCmd)
        }
    }

    function apply(slug) {
        if (busy || slug === current) return
        busy = true
        runner.connectSource("fish -c 'tema " + slug + "'")
    }

    // matriz de cisalhamento: inclina o retângulo como os paralelogramos do mockup
    readonly property matrix4x4 skew: Qt.matrix4x4(1, -0.36, 0, 0,  0, 1, 0, 0,  0, 0, 1, 0,  0, 0, 0, 1)
    readonly property matrix4x4 unskew: Qt.matrix4x4(1, 0.36, 0, 0,  0, 1, 0, 0,  0, 0, 1, 0,  0, 0, 0, 1)

    fullRepresentation: RowLayout {
        spacing: 6
        Layout.minimumWidth: implicitWidth
        Layout.preferredWidth: implicitWidth

        Repeater {
            model: root.variants
            delegate: Item {
                id: chip
                required property var modelData
                readonly property bool active: modelData.slug === root.current
                implicitWidth: label.implicitWidth + 26
                implicitHeight: 26
                opacity: root.busy && !active ? 0.5 : 1

                Rectangle {
                    anchors.fill: parent
                    color: chip.active ? Kirigami.Theme.highlightColor : "transparent"
                    border.color: chip.active ? Kirigami.Theme.highlightColor
                                              : Kirigami.ColorUtils.linearInterpolation(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.35)
                    border.width: 1
                    transform: Matrix4x4 { matrix: root.skew }
                    transformOrigin: Item.Center
                }

                Text {
                    id: label
                    anchors.centerIn: parent
                    text: chip.modelData.label
                    color: chip.active ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
                    font.family: "Share Tech Mono"
                    font.pixelSize: 12
                    font.letterSpacing: 1
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.apply(chip.modelData.slug)
                }
            }
        }
    }
}
