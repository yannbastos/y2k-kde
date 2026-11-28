// retângulo inclinado (paralelogramo), como os chips do mockup
import QtQuick

Rectangle {
    property real angle: 20
    readonly property real s: Math.tan(angle * Math.PI / 180)
    antialiasing: true
    transform: Matrix4x4 {
        matrix: Qt.matrix4x4(1, -s, 0, s * height / 2,  0, 1, 0, 0,  0, 0, 1, 0,  0, 0, 0, 1)
    }
}
