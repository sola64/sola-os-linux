// Écran de connexion Sola OS (SDDM, Qt 6). Uniquement QtQuick : pas de dépendance à un style.
import QtQuick

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#0a090d"

    readonly property color accent: config.accent ? config.accent : "#ff9f43"
    readonly property color cream: "#f5f3ef"
    readonly property string fontFamily: config.font ? config.font : "Inter"

    property int userIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    readonly property var currentUser: users.count > 0 ? users.itemAt(Math.min(userIndex, users.count - 1)) : null
    readonly property var currentSession: sessions.count > 0 ? sessions.itemAt(Math.min(sessionIndex, sessions.count - 1)) : null

    function power(action) {
        if (action === "suspend") sddm.suspend()
        else if (action === "reboot") sddm.reboot()
        else if (action === "poweroff") sddm.powerOff()
    }

    function doLogin() {
        if (!currentUser) return
        message.text = ""
        sddm.login(currentUser.loginName, password.text, sessionIndex)
    }

    // Lecture des modèles SDDM (utilisateurs, sessions) sans QtQuick.Controls.
    Item {
        visible: false
        Repeater {
            id: users
            model: userModel
            delegate: Item {
                property string loginName: model.name
                property string realName: model.realName
                property string avatar: model.icon
            }
        }
        Repeater {
            id: sessions
            model: sessionModel
            delegate: Item { property string sessionName: model.name }
        }
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            password.text = ""
            message.text = "Mot de passe incorrect"
            shake.start()
            password.forceActiveFocus()
        }
    }

    Image {
        anchors.fill: parent
        source: config.background
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
    Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.28 }

    // Heure et date
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.10
        spacing: 2
        Text {
            id: clock
            anchors.horizontalCenter: parent.horizontalCenter
            color: root.cream
            font.family: root.fontFamily
            font.pixelSize: Math.round(root.height * 0.09)
            font.weight: Font.DemiBold
        }
        Text {
            id: date
            anchors.horizontalCenter: parent.horizontalCenter
            color: root.cream
            opacity: 0.8
            font.family: root.fontFamily
            font.pixelSize: Math.round(root.height * 0.022)
        }
    }
    Timer {
        interval: 1000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            var now = new Date()
            clock.text = Qt.formatTime(now, "HH:mm")
            date.text = now.toLocaleDateString(Qt.locale("fr_FR"), "dddd d MMMM")
        }
    }

    // Carte de connexion
    Column {
        id: card
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: root.height * 0.08
        spacing: 14

        Item {
            width: 104; height: 104
            anchors.horizontalCenter: parent.horizontalCenter
            Rectangle {
                id: avatarBg
                anchors.fill: parent
                radius: width / 2
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#ffd166" }
                    GradientStop { position: 1.0; color: "#ff7a2e" }
                }
                Text {
                    anchors.centerIn: parent
                    visible: !avatarImg.visible
                    text: root.currentUser ? (root.currentUser.realName || root.currentUser.loginName).charAt(0).toUpperCase() : ""
                    color: "#1c1820"
                    font.family: root.fontFamily
                    font.pixelSize: 44
                    font.weight: Font.Bold
                }
            }
            Image {
                id: avatarImg
                anchors.fill: parent
                source: root.currentUser && root.currentUser.avatar ? "file://" + root.currentUser.avatar : ""
                visible: status === Image.Ready
                fillMode: Image.PreserveAspectCrop
                layer.enabled: false
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 12
            Text {
                text: "‹"
                visible: users.count > 1
                color: root.cream; opacity: 0.7
                font.pixelSize: 26
                MouseArea { anchors.fill: parent; anchors.margins: -8; onClicked: root.userIndex = (root.userIndex - 1 + users.count) % users.count }
            }
            Text {
                text: root.currentUser ? (root.currentUser.realName || root.currentUser.loginName) : ""
                color: root.cream
                font.family: root.fontFamily
                font.pixelSize: 22
                font.weight: Font.DemiBold
            }
            Text {
                text: "›"
                visible: users.count > 1
                color: root.cream; opacity: 0.7
                font.pixelSize: 26
                MouseArea { anchors.fill: parent; anchors.margins: -8; onClicked: root.userIndex = (root.userIndex + 1) % users.count }
            }
        }

        Rectangle {
            id: field
            width: 280; height: 40
            radius: 12
            anchors.horizontalCenter: parent.horizontalCenter
            color: Qt.rgba(1, 1, 1, 0.14)
            border.width: 1
            border.color: password.activeFocus ? root.accent : Qt.rgba(1, 1, 1, 0.22)

            TextInput {
                id: password
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 44
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                passwordCharacter: "●"
                color: root.cream
                selectionColor: root.accent
                font.family: root.fontFamily
                font.pixelSize: 15
                clip: true
                focus: true
                onAccepted: root.doLogin()
            }
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                visible: password.text.length === 0
                text: "Mot de passe"
                color: root.cream; opacity: 0.55
                font.family: root.fontFamily
                font.pixelSize: 15
            }
            Rectangle {
                width: 28; height: 28; radius: 14
                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                color: root.accent
                opacity: password.text.length > 0 ? 1 : 0.45
                Text { anchors.centerIn: parent; text: "→"; color: "#1c1820"; font.pixelSize: 16; font.bold: true }
                MouseArea { anchors.fill: parent; onClicked: root.doLogin() }
            }

            SequentialAnimation {
                id: shake
                NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: -10; duration: 50 }
                NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: 10; duration: 70 }
                NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: -6; duration: 60 }
                NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: 0; duration: 50 }
            }
        }

        Text {
            id: message
            anchors.horizontalCenter: parent.horizontalCenter
            color: "#ff5d5d"
            font.family: root.fontFamily
            font.pixelSize: 14
            height: 18
        }
    }

    // Session (en bas à gauche) : cliquer pour changer.
    Text {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 28
        text: root.currentSession ? "Session : " + root.currentSession.sessionName + (sessions.count > 1 ? "  ⌄" : "") : ""
        color: root.cream; opacity: 0.75
        font.family: root.fontFamily
        font.pixelSize: 14
        MouseArea {
            anchors.fill: parent
            enabled: sessions.count > 1
            onClicked: root.sessionIndex = (root.sessionIndex + 1) % sessions.count
        }
    }

    // Boutons d'alimentation (en bas à droite)
    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 24
        spacing: 22
        Repeater {
            model: [
                { label: "Veille", glyph: "☾", can: sddm.canSuspend, act: "suspend" },
                { label: "Redémarrer", glyph: "↻", can: sddm.canReboot, act: "reboot" },
                { label: "Éteindre", glyph: "⏻", can: sddm.canPowerOff, act: "poweroff" }
            ]
            delegate: Column {
                visible: modelData.can
                spacing: 4
                Rectangle {
                    width: 42; height: 42; radius: 21
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: hover.containsMouse ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(1, 1, 1, 0.12)
                    Text { anchors.centerIn: parent; text: modelData.glyph; color: root.cream; font.pixelSize: 19 }
                    MouseArea { id: hover; anchors.fill: parent; hoverEnabled: true; onClicked: root.power(modelData.act) }
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: modelData.label
                    color: root.cream; opacity: 0.75
                    font.family: root.fontFamily
                    font.pixelSize: 12
                }
            }
        }
    }

    Component.onCompleted: password.forceActiveFocus()
}
