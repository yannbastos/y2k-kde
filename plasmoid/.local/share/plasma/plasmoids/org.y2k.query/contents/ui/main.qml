// y2k-kde — pesquisa flutuante "QUERY // 01". O widget ocupa 2px no painel; o atalho global dele
// abre uma janela centralizada (PlasmaCore.Dialog com location Floating).
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.private.kicker as Kicker

PlasmoidItem {
    id: root

    preferredRepresentation: compactRepresentation
    compactRepresentation: Item {
        Layout.minimumWidth: 2
        Layout.maximumWidth: 2
    }

    // mesmo modelo do launcher; aqui entram também calculadora, conversor e arquivos recentes
    Kicker.RunnerModel {
        id: runnerModel
        appletInterface: root
        mergeResults: true
        runners: ["krunner_services", "krunner_systemsettings", "calculator", "unitconverter", "krunner_recentdocuments"]
        query: janela.visible ? painel.texto : ""
    }

    PlasmaCore.Dialog {
        id: janela
        title: "y2kquery"
        location: PlasmaCore.Types.Floating
        flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
        backgroundHints: PlasmaCore.Types.NoBackground
        hideOnWindowDeactivate: true
        mainItem: QueryPanel {
            id: painel
            runnerModel: runnerModel
            onFechar: janela.visible = false
        }
    }

    function abrir() {
        const tela = Plasmoid.containment.screenGeometry
        painel.reiniciar()
        janela.visible = true
        janela.x = Math.round(tela.x + (tela.width - janela.width) / 2)
        janela.y = Math.round(tela.y + tela.height / 5)
        janela.requestActivate()
        painel.focar()
    }

    Plasmoid.onActivated: janela.visible ? janela.visible = false : abrir()
}
