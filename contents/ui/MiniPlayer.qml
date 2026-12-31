import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.mpris as Mpris
import "."

// cápsula que asoma en la píldora chica mientras suena algo, en el lugar de volumen/batería
// única parte del shell con color (de la carátula), a propósito, no se extiende a nada más
Item {
    id: root

    Mpris.Mpris2Model {
        id: mpris
    }

    readonly property var player: mpris.currentPlayer

    readonly property int estado: player?.playbackStatus ?? Mpris.PlaybackStatus.Stopped
    readonly property bool isPlaying: estado === Mpris.PlaybackStatus.Playing

    // se muestra sonando o en pausa, no si está parado del todo
    readonly property bool active: Cfg.showMini && player !== null && estado !== Mpris.PlaybackStatus.Stopped

    readonly property string artUrl: player?.artUrl ?? ""

    implicitWidth: fila.implicitWidth + 4
    implicitHeight: 28

    // se carga aunque no se dibuje, kirigami saca el color de acá
    Image {
        id: cover
        anchors.fill: parent
        source: root.artUrl
        asynchronous: true
        cache: true
        sourceSize.width: 64
        sourceSize.height: 64
        visible: false
    }

    Kirigami.ImageColors {
        id: paleta
        source: cover.status === Image.Ready ? cover : null
    }

    // sin carátula, gris de tarjeta, nunca un color inventado
    readonly property color tono: Qt.rgba(1, 1, 1, 0.10)

    // blanco o negro según lo claro que sea el fondo, coeficientes de luminancia de siempre
    readonly property color tinta: Theme.fg

    Rectangle {
        id: capsula
        anchors.fill: parent
        radius: height / 2
        color: "transparent"
        border.width: 0
        border.color: Qt.rgba(1, 1, 1, 0.14)

        // acá y no en tono porque tono es readonly y no admite Behavior
        Behavior on color {
            ColorAnimation {
                duration: Theme.durLong
            }
        }

        Row {
            id: fila
            anchors.centerIn: parent
            spacing: 5

            Item {
                anchors.verticalCenter: parent.verticalCenter
                width: 20
                height: 22

                Row {
                    anchors.centerIn: parent
                    spacing: 2

                    Repeater {
                        model: [6, 12, 16, 9, 5]

                        Rectangle {
                            required property var modelData
                            anchors.verticalCenter: parent.verticalCenter
                            width: 2
                            height: modelData
                            radius: 1
                            color: Qt.alpha(Theme.fg,
                                root.isPlaying ? 0.85 : 0.40)
                        }
                    }
                }
            }

            component MiniBtn: Rectangle {
                id: mb
                property string icono: ""
                property int tam: 16
                property bool featured: false
                signal apretado

                anchors.verticalCenter: parent.verticalCenter
                width: featured ? 28 : 24
                height: featured ? 28 : 24
                radius: height / 2
                color: mbMa.containsMouse
                    ? Qt.alpha(root.tinta, 0.25)
                    : featured
                        ? Qt.alpha(root.tinta, 0.13)
                        : "transparent"
                scale: mbMa.pressed ? 0.88 : 1.0

                Behavior on color {
                    ColorAnimation {
                        duration: Theme.durShort
                    }
                }
                Behavior on scale {
                    NumberAnimation {
                        duration: Theme.durShort
                        easing.type: Easing.Bezier
                        easing.bezierCurve: Theme.emphasizedDecel
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: mb.icono
                    color: root.tinta
                    font.family: Theme.fontIcons
                    font.pixelSize: mb.tam
                }

                MouseArea {
                    id: mbMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mb.apretado()
                }
            }

            MiniBtn {
                icono: Icons.prev
                onApretado: root.player?.Previous()
            }

            MiniBtn {
                icono: root.isPlaying ? Icons.pause : Icons.play
                tam: 19
                featured: true
                onApretado: root.player?.PlayPause()
            }

            MiniBtn {
                icono: Icons.next
                onApretado: root.player?.Next()
            }
        }
    }
}
