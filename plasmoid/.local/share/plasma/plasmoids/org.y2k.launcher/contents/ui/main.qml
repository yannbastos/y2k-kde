// y2k-kde — menu de aplicativos (Conceito A: MEMORY CARD)
// Modelos e ações são os mesmos do Kickoff (org.kde.plasma.private.kicker).
// Moldura e faixa do topo vêm do estilo do Plasma Y2K: aqui não se desenha borda externa.
import QtCore
import QtQuick
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.kicker as Kicker

PlasmoidItem {
    id: root

    preferredRepresentation: compactRepresentation

    readonly property alias rootModel: rootModel
    readonly property alias runnerModel: runnerModel
    readonly property alias systemModel: systemModel
    property string query: ""

    Kicker.RootModel {
        id: rootModel
        autoPopulate: false
        appletInterface: root
        flat: true
        sorted: true
        showSeparators: false
        showRootSeparator: false
        showTopLevelItems: false
        showAllApps: true
        showAllAppsCategorized: false
        showRecentApps: false
        showRecentDocs: false
        showPowerSession: false
        showFavoritesPlaceholder: true
        Component.onCompleted: {
            favoritesModel.initForClient("org.y2k.launcher.favorites.instance-" + Plasmoid.id)
            refresh()
        }
    }

    Kicker.RunnerModel {
        id: runnerModel
        appletInterface: root
        query: root.query
        mergeResults: true
        // só aplicativos e configurações do sistema: nada de histórico, favoritos do navegador ou arquivos
        runners: ["krunner_services", "krunner_systemsettings"]
        favoritesModel: rootModel.favoritesModel
    }

    Kicker.SystemModel {
        id: systemModel
        favoritesModel: rootModel.systemFavoritesModel
    }

    compactRepresentation: MouseArea {
        property bool wasExpanded: false
        onPressed: wasExpanded = root.expanded
        onClicked: root.expanded = !wasExpanded
        Kirigami.Icon {
            anchors.fill: parent
            source: StandardPaths.writableLocation(StandardPaths.GenericDataLocation) + "/y2k-kde/y2k-star.svg"
        }
    }

    fullRepresentation: FullRepresentation { launcher: root }

    Component.onCompleted: Plasmoid.activationTogglesExpanded = true
}
