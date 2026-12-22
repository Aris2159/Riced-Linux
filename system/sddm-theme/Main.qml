// Main.qml - login screen: tinted wallpaper, clock, logo, fading password.
// Colours and tint come from theme.conf (written by wallust).
import QtQuick 2.15
import QtQuick.Controls 2.15

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "black"

    property string user: "aris"
    property int session: sessionModel.lastIndex

    // Wallpaper with a black tint
    Image {
        anchors.fill: parent
        source: config.background
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
    Rectangle { anchors.fill: parent; color: "black"; opacity: Number(config.tint) }

    // Clock and date at the top
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: parent.height * 0.10
        spacing: 4
        Text {
            id: clock
            anchors.horizontalCenter: parent.horizontalCenter
            color: config.fg; font.family: config.font; font.pixelSize: 72; font.bold: true
        }
        Text {
            id: date
            anchors.horizontalCenter: parent.horizontalCenter
            color: config.fg; font.family: config.font; font.pixelSize: 20; opacity: 0.8
        }
        Timer {
            interval: 1000; running: true; repeat: true; triggeredOnStart: true
            onTriggered: {
                var now = new Date()
                clock.text = Qt.formatTime(now, "hh:mm AP")
                date.text = Qt.formatDate(now, "dddd, d MMMM yyyy")
            }
        }
    }

    // Logo on top, then name, then the password (fades in when you type)
    Column {
        id: loginBox
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 40
        spacing: 16
        Behavior on opacity { NumberAnimation { duration: 400 } }

        Image {
            source: "avatar.png"
            width: 140; height: 140
            smooth: true
            anchors.horizontalCenter: parent.horizontalCenter
        }
        Text {
            text: root.user
            anchors.horizontalCenter: parent.horizontalCenter
            color: config.fg; font.family: config.font; font.pixelSize: 24; font.bold: true
        }

        Item {
            width: 320; height: 48
            anchors.horizontalCenter: parent.horizontalCenter

            Text {
                anchors.centerIn: parent
                text: "Start typing to log in"
                color: config.fg; font.family: config.font; font.pixelSize: 16
                opacity: password.text.length > 0 ? 0 : 0.6
                Behavior on opacity { NumberAnimation { duration: 250 } }
            }

            TextField {
                id: password
                anchors.fill: parent
                focus: true
                echoMode: TextInput.Password
                passwordCharacter: "•"
                horizontalAlignment: TextInput.AlignHCenter
                color: config.fg; font.family: config.font; font.pixelSize: 20
                opacity: text.length > 0 ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 250 } }
                background: Rectangle {
                    radius: 14
                    color: config.bg
                    border.color: config.accent
                    border.width: 2
                }
                onAccepted: {
                    message.text = ""
                    sddm.login(root.user, text, root.session)
                }
            }
        }

        Text {
            id: message
            anchors.horizontalCenter: parent.horizontalCenter
            color: config.accent; font.family: config.font; font.pixelSize: 15
            text: ""
        }
    }

    // Wrong password: shake
    SequentialAnimation {
        id: shake
        loops: 2
        NumberAnimation { target: loginBox; property: "anchors.horizontalCenterOffset"; to: -14; duration: 50 }
        NumberAnimation { target: loginBox; property: "anchors.horizontalCenterOffset"; to: 14;  duration: 100 }
        NumberAnimation { target: loginBox; property: "anchors.horizontalCenterOffset"; to: 0;   duration: 50 }
    }

    // Right password: fade everything out
    Rectangle {
        id: fade
        anchors.fill: parent
        color: "black"
        opacity: 0
        Behavior on opacity { NumberAnimation { duration: 500 } }
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            password.text = ""
            message.text = "Wrong password"
            shake.start()
            password.forceActiveFocus()
        }
        function onLoginSucceeded() {
            loginBox.opacity = 0
            fade.opacity = 1
        }
    }

    // Wi-Fi and Bluetooth (top right) - from /run/sddm-status.txt
    Text {
        id: netStatus
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 30
        color: config.fg; font.family: config.font; font.pixelSize: 18
        text: ""
    }
    Timer {
        interval: 3000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            var x = new XMLHttpRequest()
            x.onreadystatechange = function() {
                if (x.readyState === XMLHttpRequest.DONE && x.responseText)
                    netStatus.text = x.responseText.trim()
            }
            x.open("GET", "file:///run/sddm-status.txt")
            x.send()
        }
    }

    // Sleep / Restart / Shut down (bottom right)
    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 30
        spacing: 14
        Repeater {
            model: [
                { icon: "󰤄", label: "Sleep",     act: 0 },
                { icon: "󰜉", label: "Restart",   act: 1 },
                { icon: "󰐥", label: "Shut down", act: 2 }
            ]
            delegate: Rectangle {
                width: 96; height: 86; radius: 14
                color: mouse.containsMouse ? config.accent : config.bg
                Column {
                    anchors.centerIn: parent
                    spacing: 4
                    Text {
                        text: modelData.icon
                        anchors.horizontalCenter: parent.horizontalCenter
                        font.family: config.font; font.pixelSize: 28
                        color: mouse.containsMouse ? config.bg : config.accent
                    }
                    Text {
                        text: modelData.label
                        anchors.horizontalCenter: parent.horizontalCenter
                        font.family: config.font; font.pixelSize: 13
                        color: mouse.containsMouse ? config.bg : config.fg
                    }
                }
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        if (modelData.act === 0) sddm.suspend()
                        else if (modelData.act === 1) sddm.reboot()
                        else sddm.powerOff()
                    }
                }
            }
        }
    }

    Component.onCompleted: password.forceActiveFocus()
}
