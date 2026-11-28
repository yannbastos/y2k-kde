// ícone dessaturado e tingido com a cor do texto
import QtQuick
import QtQuick.Effects

MultiEffect {
    property color tint
    readonly property bool lightInk: tint.hslLightness > 0.5
    saturation: -1.0
    brightness: lightInk ? 0.35 : 0.0
    colorization: 1.0
    colorizationColor: tint
}
