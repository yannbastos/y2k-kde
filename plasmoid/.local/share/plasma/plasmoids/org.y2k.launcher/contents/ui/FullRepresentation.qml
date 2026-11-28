import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PC3
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami
import org.kde.coreaddons as KCoreAddons

FocusScope {
    id: view

    required property var launcher
    readonly property string fMono: "Share Tech Mono"
    readonly property color cLine: Kirigami.ColorUtils.linearInterpolation(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.3)

    property int category: 0
    property string zone: "grid"          // "grid" ou "cats" (Tab alterna)
    property var categoryModel: null
    property string categoryName: ""
    property int appCount: 0
    readonly property bool searching: launcher.query.length > 0
    property var searchModel: null

    Layout.minimumWidth: 620
    Layout.preferredWidth: 620
    Layout.minimumHeight: 660
    Layout.preferredHeight: 660

    Kirigami.Theme.colorSet: Kirigami.Theme.Window
    Kirigami.Theme.inherit: false

    function pad(n, size) { return String(n).padStart(size, "0") }

    // modelForRow() não cria dependência no QML, então a atualização é explícita
    function updateModels() {
        const root = launcher.rootModel
        categoryModel = category === 0 ? root.favoritesModel : root.modelForRow(category)
        // 0 = Qt.DisplayRole
        categoryName = category === 1 ? "TODOS" : String(root.data(root.index(category, 0), 0) || "").toUpperCase()
        const all = root.count > 1 ? root.modelForRow(1) : null
        appCount = all ? all.count : 0
        searchModel = launcher.runnerModel.count ? launcher.runnerModel.modelForRow(0) : null
        grid.currentIndex = 0
    }

    function selectCategory(i) {
        if (i < 0 || i >= launcher.rootModel.count) return
        searchField.text = ""
        category = i
        updateModels()
    }

    function activate(index) {
        const model = grid.model
        if (!model || index < 0) return
        if (model.trigger(index, "", null)) launcher.expanded = false
    }

    function reset() {
        searchField.text = ""
        category = 0
        zone = "grid"
        updateModels()
        searchField.forceActiveFocus()
    }

    onCategoryChanged: catList.positionViewAtIndex(category, ListView.Contain)
    Component.onCompleted: Qt.callLater(reset)

    Connections {
        target: view.launcher
        function onExpandedChanged() { if (view.launcher.expanded) Qt.callLater(view.reset) }
    }
    Connections {
        target: view.launcher.rootModel
        ignoreUnknownSignals: true
        function onCountChanged() { Qt.callLater(view.updateModels) }
        function onRefreshed() { Qt.callLater(view.updateModels) }
    }
    Connections {
        target: view.launcher.runnerModel
        function onCountChanged() { Qt.callLater(view.updateModels) }
    }

    KCoreAddons.KUser { id: user }

    PlasmaExtras.Menu {
        id: favMenu
        property string favoriteId
        property bool isFav: false
        PlasmaExtras.MenuItem {
            text: favMenu.isFav ? "Remover dos favoritos" : "Adicionar aos favoritos"
            icon: favMenu.isFav ? "bookmark-remove" : "bookmark-new"
            onClicked: {
                const fav = view.launcher.rootModel.favoritesModel
                if (favMenu.isFav) fav.removeFavorite(favMenu.favoriteId)
                else fav.addFavorite(favMenu.favoriteId)
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // ---------- a) cabeçalho ----------
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 38
            Kirigami.Theme.colorSet: Kirigami.Theme.Header
            Kirigami.Theme.inherit: false
            color: Kirigami.Theme.backgroundColor

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 8
                spacing: 14
                Item {
                    implicitWidth: chipText.implicitWidth + 20
                    implicitHeight: 20
                    SkewBox { anchors.fill: parent; color: "transparent"; border.width: 1; border.color: Kirigami.Theme.textColor }
                    Text { id: chipText; anchors.centerIn: parent; text: "LAUNCH // 01"; color: Kirigami.Theme.textColor; font.family: view.fMono; font.pixelSize: 11; font.letterSpacing: 1 }
                }
                Text { text: "MEMORY CARD (8MB) / SLOT 1"; color: Kirigami.Theme.textColor; font.family: "Michroma"; font.pixelSize: 10 }
                Item { Layout.fillWidth: true }
                Text { text: user.loginName.toUpperCase(); color: Kirigami.Theme.textColor; font.family: view.fMono; font.pixelSize: 11; textFormat: Text.PlainText }
                Rectangle {
                    implicitWidth: 22; implicitHeight: 22
                    color: Kirigami.Theme.negativeTextColor
                    Text { anchors.centerIn: parent; text: "18"; color: Kirigami.Theme.backgroundColor; font.family: "Bebas Neue"; font.pixelSize: 16 }
                }
            }
        }

        // ---------- b) busca ----------
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 40
            Layout.leftMargin: 14
            Layout.rightMargin: 12
            spacing: 10

            Canvas {
                implicitWidth: 18; implicitHeight: 18
                property color ink: Kirigami.Theme.textColor
                onInkChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d")
                    c.reset()
                    c.strokeStyle = ink
                    c.lineWidth = 1
                    c.beginPath(); c.arc(9, 9, 5, 0, Math.PI * 2); c.stroke()
                    c.beginPath()
                    c.moveTo(9, 0); c.lineTo(9, 5); c.moveTo(9, 13); c.lineTo(9, 18)
                    c.moveTo(0, 9); c.lineTo(5, 9); c.moveTo(13, 9); c.lineTo(18, 9)
                    c.stroke()
                }
            }

            TextInput {
                id: searchField
                Layout.fillWidth: true
                focus: true
                clip: true
                color: Kirigami.Theme.textColor
                selectionColor: Kirigami.Theme.highlightColor
                selectedTextColor: Kirigami.Theme.highlightedTextColor
                font.family: view.fMono
                font.pixelSize: 14
                onTextChanged: { view.launcher.query = text; view.zone = "grid"; grid.currentIndex = 0 }

                Text {
                    anchors.fill: parent
                    visible: searchField.text.length === 0
                    text: "BUSCAR APLICATIVO_"
                    color: Kirigami.Theme.disabledTextColor
                    font: searchField.font
                }

                // o foco fica sempre aqui: digitar já busca, e as setas comandam a grade
                Keys.priority: Keys.BeforeItem
                Keys.onPressed: event => {
                    const cats = view.zone === "cats"
                    event.accepted = true
                    switch (event.key) {
                    case Qt.Key_Escape: view.launcher.expanded = false; break
                    case Qt.Key_Tab:
                    case Qt.Key_Backtab: view.zone = cats ? "grid" : "cats"; break
                    case Qt.Key_Return:
                    case Qt.Key_Enter:
                        if (cats) view.zone = "grid"; else view.activate(grid.currentIndex)
                        break
                    case Qt.Key_Up:
                        if (cats) view.selectCategory(view.category - 1); else grid.moveCurrentIndexUp()
                        break
                    case Qt.Key_Down:
                        if (cats) view.selectCategory(view.category + 1); else grid.moveCurrentIndexDown()
                        break
                    case Qt.Key_Left:
                        if (!cats) grid.moveCurrentIndexLeft()
                        break
                    case Qt.Key_Right:
                        if (cats) view.zone = "grid"; else grid.moveCurrentIndexRight()
                        break
                    default: event.accepted = false
                    }
                }
            }

            Text { text: "ALT+F1"; color: Kirigami.Theme.disabledTextColor; font.family: view.fMono; font.pixelSize: 11 }
        }
        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: view.cLine }

        // ---------- c) corpo ----------
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 10

            ListView {
                id: catList
                Layout.preferredWidth: 176
                Layout.fillHeight: true
                Layout.topMargin: 8
                Layout.leftMargin: 6
                clip: true
                spacing: 3
                boundsBehavior: Flickable.StopAtBounds
                model: view.launcher.rootModel
                delegate: Item {
                    id: cat
                    required property int index
                    required property var model
                    readonly property bool selected: !view.searching && index === view.category
                    width: ListView.view.width
                    height: 24

                    SkewBox {
                        angle: 12
                        anchors.fill: parent
                        anchors.leftMargin: 4
                        anchors.rightMargin: 4
                        color: cat.selected ? Kirigami.Theme.highlightColor : "transparent"
                        border.width: catMouse.containsMouse || (cat.selected && view.zone === "cats") ? 1 : 0
                        border.color: Kirigami.Theme.textColor
                    }
                    Text {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 8
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        text: view.pad(cat.index, 2) + " " + (cat.index === 1 ? "TODOS" : String(cat.model.display).toUpperCase())
                        color: cat.selected ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
                        font.family: view.fMono
                        font.pixelSize: 12
                    }
                    MouseArea { id: catMouse; anchors.fill: parent; hoverEnabled: true; onClicked: view.selectCategory(cat.index) }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.topMargin: 8
                spacing: 6

                Text {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    color: Kirigami.Theme.disabledTextColor
                    font.family: view.fMono
                    font.pixelSize: 11
                    text: (view.searching ? "BUSCA" : view.categoryName) + " // " + view.pad(grid.count, 2) + " BLOCOS · ▶ 002"
                }

                PC3.ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    GridView {
                        id: grid
                        clip: true
                        model: view.searching ? view.searchModel : view.categoryModel
                        cellWidth: Math.floor(width / 3)
                        cellHeight: 120
                        boundsBehavior: Flickable.StopAtBounds
                        keyNavigationWraps: false

                        Text {
                            anchors.centerIn: parent
                            width: parent.width - 24
                            visible: grid.count === 0
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.WordWrap
                            text: view.searching ? "NENHUM RESULTADO" : (view.category === 0 ? "SEM FAVORITOS · CLIQUE DIREITO EM UM BLOCO PARA ADICIONAR" : "VAZIO")
                            color: Kirigami.Theme.disabledTextColor
                            font.family: view.fMono
                            font.pixelSize: 11
                        }

                        delegate: Item {
                            id: cell
                            required property int index
                            required property var model
                            readonly property bool hot: mouse.containsMouse || GridView.isCurrentItem
                            readonly property color ink: hot ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
                            width: grid.cellWidth
                            height: grid.cellHeight

                            Rectangle {
                                anchors.fill: parent
                                anchors.margins: 4
                                color: cell.hot ? Kirigami.Theme.highlightColor : "transparent"
                                border.width: 1
                                border.color: cell.hot ? Kirigami.Theme.highlightColor : view.cLine

                                Text { x: 6; y: 3; text: "APP-" + view.pad(cell.index + 1, 4); color: cell.ink; opacity: 0.75; font.family: view.fMono; font.pixelSize: 9 }
                                Text { anchors.right: parent.right; anchors.rightMargin: 5; y: 1; text: "+"; color: cell.ink; font.family: view.fMono; font.pixelSize: 12 }

                                Kirigami.Icon {
                                    id: appIcon
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    y: 22
                                    width: 30; height: 30
                                    source: cell.model.decoration
                                    visible: Plasmoid.configuration.colorIcons
                                }
                                MonoIcon {
                                    anchors.fill: appIcon
                                    visible: !Plasmoid.configuration.colorIcons
                                    source: appIcon
                                    tint: cell.ink
                                }
                                Column {
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    anchors.margins: 5
                                    Text {
                                        width: parent.width
                                        horizontalAlignment: Text.AlignHCenter
                                        elide: Text.ElideRight
                                        textFormat: Text.PlainText
                                        text: String(cell.model.display).toUpperCase()
                                        color: cell.ink
                                        font.family: "Rajdhani"; font.bold: true; font.pixelSize: 14
                                    }
                                    Text {
                                        width: parent.width
                                        horizontalAlignment: Text.AlignHCenter
                                        elide: Text.ElideRight
                                        textFormat: Text.PlainText
                                        text: cell.model.description || ""
                                        color: cell.ink
                                        opacity: 0.75
                                        font.family: "Rajdhani"; font.pixelSize: 11
                                    }
                                }
                            }

                            MouseArea {
                                id: mouse
                                anchors.fill: parent
                                hoverEnabled: true
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onClicked: event => {
                                    grid.currentIndex = cell.index
                                    view.zone = "grid"
                                    if (event.button === Qt.LeftButton) { view.activate(cell.index); return }
                                    const id = cell.model.favoriteId
                                    if (!id) return
                                    favMenu.favoriteId = id
                                    favMenu.isFav = view.launcher.rootModel.favoritesModel.isFavorite(id)
                                    favMenu.visualParent = mouse
                                    favMenu.open(event.x, event.y)
                                }
                            }
                        }
                    }
                }
            }
        }

        // ---------- d) rodapé ----------
        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: view.cLine }
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 38
            Layout.leftMargin: 12
            Layout.rightMargin: 10
            spacing: 10

            Row {
                spacing: 2
                Repeater {
                    model: [2, 1, 3, 1, 1, 2, 3, 1, 2, 1, 3, 2, 1, 2]
                    Rectangle { required property int modelData; width: modelData; height: 18; color: Kirigami.Theme.textColor }
                }
            }
            Text { text: "SLUS-Y2K · " + view.pad(view.appCount, 2) + " APPS"; color: Kirigami.Theme.textColor; font.family: view.fMono; font.pixelSize: 11 }
            Item { Layout.fillWidth: true }
            Text { text: "PWR //"; color: Kirigami.Theme.disabledTextColor; font.family: view.fMono; font.pixelSize: 11 }

            Repeater {
                model: view.launcher.systemModel
                delegate: Item {
                    id: power
                    required property int index
                    required property var model
                    readonly property string label: ({ "suspend": "SUSP", "reboot": "REBOOT", "shutdown": "OFF" })[model.favoriteId] || ""
                    readonly property bool off: model.favoriteId === "shutdown"
                    visible: label !== ""
                    implicitWidth: powerText.implicitWidth + 24
                    implicitHeight: 22
                    Kirigami.Theme.colorSet: Kirigami.Theme.Button
                    Kirigami.Theme.inherit: false

                    SkewBox {
                        anchors.fill: parent
                        color: power.off ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.backgroundColor
                        border.width: 1
                        border.color: powerMouse.containsMouse ? Kirigami.Theme.textColor : view.cLine
                    }
                    Text {
                        id: powerText
                        anchors.centerIn: parent
                        text: power.label
                        color: power.off ? Kirigami.Theme.backgroundColor : Kirigami.Theme.textColor
                        font.family: view.fMono
                        font.pixelSize: 11
                    }
                    MouseArea {
                        id: powerMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: { view.launcher.expanded = false; view.launcher.systemModel.trigger(power.index, "", null) }
                    }
                }
            }
        }
    }
}
