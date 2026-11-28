import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_colorIcons: colorIcons.checked

    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: colorIcons
            Kirigami.FormData.label: "Ícones:"
            text: "Usar ícones coloridos"
        }
    }
}
