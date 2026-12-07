/* Diaporama affiché pendant l'installation de Sola OS. */
import QtQuick 2.15
import calamares.slideshow 1.0

Presentation {
    id: presentation

    function onActivate() { advance.running = true }
    function onLeave() { advance.running = false }

    Timer {
        id: advance
        interval: 9000
        repeat: true
        onTriggered: presentation.goToNextSlide()
    }

    Rectangle { anchors.fill: parent; color: "#141218"; z: -1 }

    component SolaSlide: Slide {
        property string titre
        property string texte
        Column {
            anchors.centerIn: parent
            width: parent.width * 0.8
            spacing: 18
            Image {
                source: "logo.png"
                width: 112; height: 112
                fillMode: Image.PreserveAspectFit
                anchors.horizontalCenter: parent.horizontalCenter
            }
            Text {
                text: titre
                color: "#f5f3ef"
                font.pixelSize: 28
                font.weight: Font.DemiBold
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }
            Text {
                text: texte
                color: "#c8c4bd"
                font.pixelSize: 16
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }
        }
    }

    SolaSlide {
        titre: "Bienvenue dans Sola OS"
        texte: "L'installation prend quelques minutes. Laissez l'ordinateur branché sur secteur."
    }
    SolaSlide {
        titre: "Une barre de menus en haut, un dock en bas"
        texte: "Le menu de l'application active, l'heure, la batterie, le Wi-Fi et le son sont toujours en haut de l'écran."
    }
    SolaSlide {
        titre: "Des logiciels à jour"
        texte: "Sola OS est basé sur Arch Linux : les mises à jour arrivent en continu. Ouvrez un terminal et tapez « sudo pacman -Syu »."
    }
    SolaSlide {
        titre: "Presque fini…"
        texte: "Au redémarrage, retirez la clé USB. Votre session vous attend."
    }
}
