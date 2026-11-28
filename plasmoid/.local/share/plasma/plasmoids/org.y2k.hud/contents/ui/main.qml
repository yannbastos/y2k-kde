// y2k-kde — HUD do sistema (mockup: SYS // MON)
// Cores: vêm do esquema de cores ativo (Kirigami.Theme), então trocam com a variante.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.sensors as Sensors
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    // ---------- paleta (do esquema ativo) ----------
    Kirigami.Theme.colorSet: Kirigami.Theme.Window
    Kirigami.Theme.inherit: false
    readonly property color cBg: Kirigami.Theme.backgroundColor
    readonly property color cText: Kirigami.Theme.textColor
    readonly property color cMuted: Kirigami.Theme.disabledTextColor
    readonly property color cAccent: Kirigami.Theme.highlightColor
    readonly property color cAlert: Kirigami.Theme.negativeTextColor
    readonly property color cBorder: Kirigami.ColorUtils.linearInterpolation(cBg, cText, 0.28)
    readonly property color cTrack: Kirigami.ColorUtils.linearInterpolation(cBg, cText, 0.12)

    readonly property string fMono: "Share Tech Mono"
    readonly property string fTitle: "Michroma"
    readonly property string fBig: "Archivo"

    // ---------- dados ----------
    Sensors.Sensor { id: cpu; sensorId: "cpu/all/usage"; updateRateLimit: 1000 }
    Sensors.Sensor { id: gpu; sensorId: "gpu/gpu0/usage"; updateRateLimit: 1000 }
    Sensors.Sensor { id: ram; sensorId: "memory/physical/usedPercent"; updateRateLimit: 2000 }
    Sensors.Sensor { id: ramUsed; sensorId: "memory/physical/used"; updateRateLimit: 2000 }
    Sensors.Sensor { id: netDown; sensorId: "network/all/download"; updateRateLimit: 1000 }

    property int battery: -1
    property string uptime: "--:--:--"
    property string schemeName: ""
    property var netHistory: []
    property string clock: Qt.formatTime(new Date(), "hh:mm:ss")

    Plasma5Support.DataSource {
        id: shell
        engine: "executable"
        interval: 5000
        connectedSources: [
            "cat /sys/class/power_supply/BAT*/capacity 2>/dev/null | head -n1",
            "cut -d. -f1 /proc/uptime",
            "kreadconfig6 --file kdeglobals --group General --key ColorScheme"
        ]
        onNewData: (source, data) => {
            const out = (data["stdout"] || "").trim()
            if (source.indexOf("power_supply") !== -1) {
                root.battery = out === "" ? -1 : parseInt(out)
            } else if (source.indexOf("uptime") !== -1) {
                const s = parseInt(out)
                const pad = (n) => (n < 10 ? "0" : "") + n
                root.uptime = pad(Math.floor(s / 3600)) + ":" + pad(Math.floor(s % 3600 / 60)) + ":" + pad(s % 60)
            } else {
                root.schemeName = out
            }
        }
    }

    Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: {
            const h = root.netHistory.slice(-29)
            h.push(Number(netDown.value) || 0)
            root.netHistory = h
            root.clock = Qt.formatTime(new Date(), "hh:mm:ss")
        }
    }

    function pct(v) { return Math.max(0, Math.min(100, Number(v) || 0)) }

    // ---------- componentes ----------
    component Module: Rectangle {
        default property alias content: inner.data
        Layout.fillWidth: true
        color: root.cBg
        border.color: root.cBorder
        border.width: 1
        implicitHeight: inner.implicitHeight + 16
        ColumnLayout {
            id: inner
            anchors.fill: parent
            anchors.margins: 8
            spacing: 6
        }
    }

    component MonoText: Text {
        color: root.cText
        font.family: root.fMono
        font.pixelSize: 11
    }

    component Metric: ColumnLayout {
        property string label
        property string value
        property real percent
        Layout.fillWidth: true
        spacing: 3
        RowLayout {
            Layout.fillWidth: true
            MonoText { text: label; color: root.cMuted }
            Item { Layout.fillWidth: true }
            Text {
                text: value
                color: root.cText
                font.family: root.fBig
                font.italic: true
                font.weight: Font.Black
                font.pixelSize: 18
            }
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 4
            color: root.cTrack
            Rectangle {
                width: parent.width * percent / 100
                height: parent.height
                color: root.cAccent
                Behavior on width { NumberAnimation { duration: 400 } }
            }
        }
    }

    fullRepresentation: Item {
        Layout.preferredWidth: 160
        Layout.preferredHeight: column.implicitHeight
        Layout.minimumWidth: 150
        Layout.minimumHeight: column.implicitHeight

        Text { text: "+"; color: root.cAccent; font.family: root.fMono; font.pixelSize: 16; x: -6; y: -12 }

        ColumnLayout {
            id: column
            anchors.left: parent.left
            anchors.right: parent.right
            spacing: 8

            // cabeçalho
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 30
                Kirigami.Theme.colorSet: Kirigami.Theme.Header
                Kirigami.Theme.inherit: false
                color: Kirigami.Theme.backgroundColor
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 6
                    Text {
                        text: "SYS // MON"
                        color: Kirigami.Theme.textColor
                        font.family: root.fMono
                        font.pixelSize: 11
                        font.letterSpacing: 2
                    }
                    Item { Layout.fillWidth: true }
                    Rectangle {
                        implicitWidth: 22; implicitHeight: 22
                        color: root.cAlert
                        Text {
                            anchors.centerIn: parent
                            text: "18"
                            color: "#FFFFFF"
                            font.family: "Bebas Neue"
                            font.pixelSize: 16
                        }
                    }
                }
            }

            // mira
            Module {
                Canvas {
                    id: crosshair
                    Layout.alignment: Qt.AlignHCenter
                    implicitWidth: 80; implicitHeight: 80
                    property color ink: root.cText
                    property color star: root.cAccent
                    onInkChanged: requestPaint()
                    onStarChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d")
                        ctx.reset()
                        ctx.scale(width / 100, height / 100)
                        ctx.strokeStyle = ink
                        ctx.lineWidth = 1
                        ctx.setLineDash([2, 4])
                        ctx.beginPath(); ctx.arc(50, 50, 34, 0, Math.PI * 2); ctx.stroke()
                        ctx.setLineDash([])
                        ctx.beginPath(); ctx.arc(50, 50, 18, 0, Math.PI * 2); ctx.stroke()
                        ctx.beginPath()
                        ctx.moveTo(50, 4); ctx.lineTo(50, 28); ctx.moveTo(50, 72); ctx.lineTo(50, 96)
                        ctx.moveTo(4, 50); ctx.lineTo(28, 50); ctx.moveTo(72, 50); ctx.lineTo(96, 50)
                        ctx.stroke()
                        ctx.fillStyle = star
                        ctx.beginPath()
                        ctx.moveTo(50, 40)
                        ctx.bezierCurveTo(51, 48, 52, 49, 60, 50)
                        ctx.bezierCurveTo(52, 51, 51, 52, 50, 60)
                        ctx.bezierCurveTo(49, 52, 48, 51, 40, 50)
                        ctx.bezierCurveTo(48, 49, 49, 48, 50, 40)
                        ctx.fill()
                    }
                }
                MonoText {
                    Layout.alignment: Qt.AlignHCenter
                    text: "NITRO-01 · SECTOR 07"
                    color: root.cMuted
                }
            }

            // métricas
            Module {
                Metric { label: "CPU"; value: Math.round(root.pct(cpu.value)) + "%"; percent: root.pct(cpu.value) }
                Metric { label: "GPU"; value: Math.round(root.pct(gpu.value)) + "%"; percent: root.pct(gpu.value) }
                Metric {
                    label: "RAM"
                    value: (Number(ramUsed.value) / 1073741824).toFixed(1).replace(".", ",") + "G"
                    percent: root.pct(ram.value)
                }
                Metric {
                    label: "BAT"
                    value: root.battery < 0 ? "AC" : root.battery + "%"
                    percent: root.battery < 0 ? 100 : root.battery
                }
            }

            // rede
            Module {
                MonoText { text: "NET ▼ 30s"; color: root.cMuted }
                Canvas {
                    id: chart
                    Layout.fillWidth: true
                    implicitHeight: 44
                    property var samples: root.netHistory
                    property color ink: root.cAccent
                    property color base: root.cBorder
                    onSamplesChanged: requestPaint()
                    onInkChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d")
                        ctx.reset()
                        ctx.strokeStyle = base
                        ctx.beginPath(); ctx.moveTo(0, height - 0.5); ctx.lineTo(width, height - 0.5); ctx.stroke()
                        if (samples.length < 2) return
                        const max = Math.max.apply(null, samples.concat([1024]))
                        ctx.strokeStyle = ink
                        ctx.lineWidth = 1.5
                        ctx.beginPath()
                        for (let i = 0; i < samples.length; i++) {
                            const x = width * i / 29
                            const y = height - 4 - (height - 8) * samples[i] / max
                            if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y)
                        }
                        ctx.stroke()
                    }
                }
            }

            // uptime + raios
            Module {
                RowLayout {
                    spacing: 8
                    Canvas {
                        implicitWidth: 52; implicitHeight: 52
                        property color ink: root.cText
                        onInkChanged: requestPaint()
                        onPaint: {
                            const ctx = getContext("2d")
                            ctx.reset()
                            ctx.strokeStyle = ink
                            ctx.lineWidth = 1
                            ctx.beginPath()
                            for (let i = 0; i < 12; i++) {
                                const a = i * Math.PI / 6
                                ctx.moveTo(26, 26)
                                ctx.lineTo(26 + 24 * Math.sin(a), 26 - 24 * Math.cos(a))
                            }
                            ctx.stroke()
                        }
                    }
                    ColumnLayout {
                        spacing: 2
                        MonoText { text: "UPTIME"; color: root.cMuted }
                        MonoText { text: root.uptime; font.pixelSize: 14 }
                    }
                }
            }

            // estrela + contador
            Module {
                RowLayout {
                    spacing: 10
                    Rectangle {
                        implicitWidth: 40; implicitHeight: 40
                        color: "transparent"
                        border.color: root.cText
                        Rectangle {
                            anchors.centerIn: parent
                            width: 30; height: 30
                            color: "transparent"
                            border.color: root.cText
                            Canvas {
                                anchors.centerIn: parent
                                width: 20; height: 20
                                property color ink: root.cText
                                onInkChanged: requestPaint()
                                onPaint: {
                                    const ctx = getContext("2d")
                                    ctx.reset()
                                    ctx.scale(width / 100, height / 100)
                                    ctx.fillStyle = ink
                                    ctx.beginPath()
                                    ctx.moveTo(50, 0)
                                    ctx.bezierCurveTo(54, 38, 62, 46, 100, 50)
                                    ctx.bezierCurveTo(62, 54, 54, 62, 50, 100)
                                    ctx.bezierCurveTo(46, 62, 38, 54, 0, 50)
                                    ctx.bezierCurveTo(38, 46, 46, 38, 50, 0)
                                    ctx.fill()
                                }
                            }
                        }
                    }
                    ColumnLayout {
                        spacing: 2
                        MonoText { text: "▶ 002"; font.pixelSize: 14 }
                        MonoText { text: root.clock; color: root.cMuted }
                    }
                }
            }

            // tema ativo
            Module {
                MonoText { text: "THEME"; color: root.cMuted }
                Text {
                    text: root.schemeName.replace(/([a-z])([A-Z])/g, "$1 $2").toUpperCase()
                    color: root.cText
                    font.family: root.fTitle
                    font.pixelSize: 11
                    font.letterSpacing: 1
                }
            }

            // código de barras
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 40
                color: "#FFFFFF"
                border.color: root.cBorder
                Row {
                    anchors.fill: parent
                    anchors.margins: 6
                    spacing: 2
                    Repeater {
                        model: [2, 1, 3, 1, 1, 2, 4, 1, 2, 1, 3, 2, 1, 2]
                        Rectangle { width: modelData; height: parent.height; color: "#131211" }
                    }
                }
            }

            MonoText { text: "SLUS-Y2K · NTSC-U"; color: root.cAccent }
        }
    }
}
