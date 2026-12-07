// Écran d'ouverture de session Sola : fond nuit, logo et barre de chargement.
import QtQuick 2.15

Rectangle {
    id: root
    color: "#0a090d"
    property int stage

    onStageChanged: {
        if (stage === 2) intro.start()
    }

    Image {
        anchors.fill: parent
        source: "file:///usr/share/wallpapers/Sola/contents/images/1920x1080.jpg"
        fillMode: Image.PreserveAspectCrop
        opacity: 0.35
    }

    Column {
        id: content
        anchors.centerIn: parent
        spacing: 24
        opacity: 0

        Image {
            id: logo
            source: "images/logo.svg"
            sourceSize.width: 128
            sourceSize.height: 128
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Rectangle {
            width: 180; height: 5; radius: 3
            anchors.horizontalCenter: parent.horizontalCenter
            color: Qt.rgba(1, 1, 1, 0.16)
            Rectangle {
                height: parent.height; radius: 3
                color: "#ff9f43"
                width: parent.width * Math.min(1, root.stage / 6)
                Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
            }
        }
    }

    NumberAnimation {
        id: intro
        target: content; property: "opacity"; to: 1
        duration: 400; easing.type: Easing.OutCubic
    }
}
