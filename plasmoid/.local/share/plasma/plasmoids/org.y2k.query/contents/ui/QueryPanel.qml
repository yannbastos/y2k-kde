// desenho da janela de pesquisa; cores sempre do Kirigami.Theme
import QtQuick
import QtQuick.Effects
import org.kde.kirigami as Kirigami

Item {
    id: view

    required property var runnerModel
    signal fechar()

    readonly property alias texto: campo.text
    property var resultados: null
    property int atual: 0
    readonly property int maximo: 8
    readonly property int total: resultados && campo.text.length ? Math.min(maximo, lista.count) : 0

    readonly property int margem: 24          // folga para a sombra e os "+" de fora
    readonly property int alturaLinha: 36
    readonly property string fMono: "Share Tech Mono"

    Kirigami.Theme.colorSet: Kirigami.Theme.Window
    Kirigami.Theme.inherit: false
    readonly property color cLinha: Kirigami.ColorUtils.linearInterpolation(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.3)

    width: 560 + 2 * margem
    height: caixa.height + 2 * margem

    function atualizar() {
        resultados = runnerModel.count ? runnerModel.modelForRow(0) : null
        atual = 0
    }
    function reiniciar() { campo.text = ""; atual = 0; relogio.agora = new Date() }
    function focar() { campo.forceActiveFocus() }
    function ativar(i) {
        if (!resultados || i < 0 || i >= total) return
        resultados.trigger(i, "", null)
        fechar()
    }
    function categoria(grupo, descricao) {
        // nome genérico curto ("Terminal"); frases longas viram "Aplicativo"
        if (grupo === "Aplicativos") return descricao && descricao.length <= 20 ? descricao : "Aplicativo"
        if (grupo === "Configurações do sistema") return "Sistema"
        return grupo
    }

    Connections {
        target: view.runnerModel
        function onCountChanged() { view.atualizar() }
    }
    onTotalChanged: if (atual >= total) atual = 0

    // clique na folga transparente conta como "fora"
    MouseArea { anchors.fill: parent; onClicked: view.fechar() }

    Item {
        id: caixa
        x: view.margem
        y: view.margem
        width: 560
        height: cabecalho.height + 3 + busca.height + 1 + view.total * view.alturaLinha + (view.total ? 8 : 0) + rodape.height

        MouseArea { anchors.fill: parent }      // cliques dentro não fecham

        Canvas {
            id: fundo
            anchors.fill: parent
            property color bg: Kirigami.Theme.backgroundColor
            property color header: cabecalho.corFundo
            property color accent: Kirigami.Theme.highlightColor
            property color linha: view.cLinha
            onBgChanged: requestPaint()
            onHeaderChanged: requestPaint()
            onAccentChanged: requestPaint()
            onHeightChanged: requestPaint()
            onPaint: {
                const c = getContext("2d"), w = width, h = height, k = 16
                const forma = (d) => {          // retângulo com os quatro cantos chanfrados
                    c.beginPath()
                    c.moveTo(k, d); c.lineTo(w - k, d); c.lineTo(w - d, k); c.lineTo(w - d, h - k)
                    c.lineTo(w - k, h - d); c.lineTo(k, h - d); c.lineTo(d, h - k); c.lineTo(d, k)
                    c.closePath()
                }
                c.reset()
                c.save()
                forma(0); c.clip()
                c.fillStyle = bg; c.fillRect(0, 0, w, h)
                c.fillStyle = header; c.fillRect(0, 0, w, 3 + cabecalho.height)
                c.fillStyle = accent; c.fillRect(0, 0, w, 3)
                c.fillStyle = linha
                c.fillRect(0, 3 + cabecalho.height + busca.height, w, 1)
                c.fillRect(0, h - rodape.height, w, 1)
                c.restore()
                forma(0.5); c.strokeStyle = linha; c.lineWidth = 1; c.stroke()
            }
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "#000000"
                shadowOpacity: 0.45
                shadowVerticalOffset: 8
                blurMax: 24
                autoPaddingEnabled: true
            }
        }

        // "+" por fora da borda: canto superior esquerdo e inferior direito
        Text { text: "+"; color: Kirigami.Theme.highlightColor; font.family: view.fMono; font.pixelSize: 18; x: -12; y: -16 }
        Text { text: "+"; color: Kirigami.Theme.highlightColor; font.family: view.fMono; font.pixelSize: 18; x: parent.width + 2; y: parent.height - 6 }

        // ---------- cabeçalho ----------
        Item {
            id: cabecalho
            y: 3
            width: parent.width
            height: 34
            Kirigami.Theme.colorSet: Kirigami.Theme.Header
            Kirigami.Theme.inherit: false
            readonly property color corFundo: Kirigami.Theme.backgroundColor

            Item {
                x: 18
                anchors.verticalCenter: parent.verticalCenter
                width: chip.implicitWidth + 20
                height: 20
                SkewBox { anchors.fill: parent; color: "transparent"; border.width: 1; border.color: Kirigami.Theme.textColor }
                Text { id: chip; anchors.centerIn: parent; text: "QUERY // 01"; color: Kirigami.Theme.textColor; font.family: view.fMono; font.pixelSize: 11; font.letterSpacing: 2 }
            }
            Text {
                id: relogio
                property date agora: new Date()
                anchors.right: parent.right
                anchors.rightMargin: 18
                anchors.verticalCenter: parent.verticalCenter
                text: "ALT+ESPAÇO · " + Qt.formatTime(agora, "hh:mm:ss")
                color: Kirigami.Theme.textColor
                font.family: view.fMono
                font.pixelSize: 11
                font.letterSpacing: 2
                Timer { interval: 1000; repeat: true; running: view.visible; onTriggered: relogio.agora = new Date() }
            }
        }

        // ---------- busca ----------
        Item {
            id: busca
            y: 3 + cabecalho.height
            width: parent.width
            height: 46

            Canvas {
                x: 20
                anchors.verticalCenter: parent.verticalCenter
                width: 18; height: 18
                property color tinta: Kirigami.Theme.textColor
                onTintaChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d")
                    c.reset()
                    c.strokeStyle = tinta
                    c.lineWidth = 1
                    c.beginPath(); c.arc(9, 9, 5, 0, Math.PI * 2); c.stroke()
                    c.beginPath()
                    c.moveTo(9, 0); c.lineTo(9, 5); c.moveTo(9, 13); c.lineTo(9, 18)
                    c.moveTo(0, 9); c.lineTo(5, 9); c.moveTo(13, 9); c.lineTo(18, 9)
                    c.stroke()
                }
            }
            TextInput {
                id: campo
                x: 50
                width: parent.width - 68
                anchors.verticalCenter: parent.verticalCenter
                focus: true
                clip: true
                color: Kirigami.Theme.textColor
                selectionColor: Kirigami.Theme.highlightColor
                selectedTextColor: Kirigami.Theme.highlightedTextColor
                font.family: "Rajdhani"
                font.bold: true
                font.pixelSize: 20
                cursorDelegate: Rectangle { width: 8; height: 20; color: Kirigami.Theme.highlightColor; visible: campo.activeFocus }
                onTextChanged: view.atual = 0

                Keys.onEscapePressed: view.fechar()
                Keys.onUpPressed: view.atual = Math.max(0, view.atual - 1)
                Keys.onDownPressed: view.atual = Math.min(view.total - 1, view.atual + 1)
                Keys.onReturnPressed: view.ativar(view.atual)
                Keys.onEnterPressed: view.ativar(view.atual)
            }
        }

        // ---------- resultados ----------
        Column {
            y: busca.y + busca.height + 5
            width: parent.width
            Repeater {
                id: lista
                model: view.resultados
                delegate: Item {
                    id: linha
                    required property int index
                    required property var model
                    readonly property bool sel: index === view.atual
                    readonly property color tinta: sel ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
                    visible: index < view.total
                    width: 560
                    height: view.alturaLinha

                    Rectangle { anchors.fill: parent; anchors.leftMargin: 1; anchors.rightMargin: 1; color: linha.sel ? Kirigami.Theme.highlightColor : "transparent" }
                    Text {
                        x: 18
                        anchors.verticalCenter: parent.verticalCenter
                        text: (linha.sel ? "▶ " : "  ") + String(linha.index + 1).padStart(2, "0")
                        color: linha.tinta
                        font.family: view.fMono
                        font.pixelSize: 12
                    }
                    Kirigami.Icon { id: icone; x: 70; anchors.verticalCenter: parent.verticalCenter; width: 20; height: 20; source: linha.model.decoration; visible: false }
                    MonoIcon { anchors.fill: icone; source: icone; tint: linha.tinta }
                    Text {
                        x: 100
                        width: parent.width - 100 - cat.width - 34
                        anchors.verticalCenter: parent.verticalCenter
                        text: String(linha.model.display)
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: linha.tinta
                        font.family: "Rajdhani"
                        font.bold: true
                        font.pixelSize: 16
                    }
                    Text {
                        id: cat
                        anchors.right: parent.right
                        anchors.rightMargin: 18
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.min(implicitWidth, 180)
                        text: view.categoria(String(linha.model.group || ""), String(linha.model.description || ""))
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: linha.sel ? linha.tinta : Kirigami.Theme.disabledTextColor
                        font.family: view.fMono
                        font.pixelSize: 11
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onPositionChanged: view.atual = linha.index
                        onClicked: view.ativar(linha.index)
                    }
                }
            }
        }

        // ---------- rodapé ----------
        Item {
            id: rodape
            anchors.bottom: parent.bottom
            width: parent.width
            height: 28
            Text { x: 18; anchors.verticalCenter: parent.verticalCenter; text: "↑↓ NAVEGAR · ENTER ABRIR · ESC FECHAR"; color: Kirigami.Theme.disabledTextColor; font.family: view.fMono; font.pixelSize: 10; font.letterSpacing: 1 }
            Text { anchors.right: parent.right; anchors.rightMargin: 18; anchors.verticalCenter: parent.verticalCenter; text: "SLUS-Y2K"; color: Kirigami.Theme.disabledTextColor; font.family: view.fMono; font.pixelSize: 10; font.letterSpacing: 1 }
        }
    }
}
