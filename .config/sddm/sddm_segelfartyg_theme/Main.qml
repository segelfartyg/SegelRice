import QtQuick
import QtQuick.Controls

Rectangle {
    id: root
    width: 1920; height: 1080
    color: "#000000"

    // Card holding the avatar and the login form
    Rectangle {
        id: card
        anchors.centerIn: parent
        width: form.width + 96
        height: form.height + 96
        radius: 20
        color: "#0d0d0d"
        border.color: "#2a2a2a"
        border.width: 1

        Column {
            id: form
            anchors.centerIn: parent
            spacing: 16

            // Round avatar with a white ring around it, separated by a black gap
            Item {
                width: 212; height: 212
                anchors.horizontalCenter: parent.horizontalCenter

                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: "transparent"
                    border.color: "#ffffff"
                    border.width: 3
                }
                // Canvas clip works with any renderer, unlike shader effects
                Canvas {
                    id: avatarCanvas
                    anchors.centerIn: parent
                    width: 180; height: 180
                    property url src: Qt.resolvedUrl(config.avatar)
                    Component.onCompleted: loadImage(src)
                    onImageLoaded: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.reset()
                        ctx.beginPath()
                        ctx.arc(width / 2, height / 2, width / 2, 0, 2 * Math.PI)
                        ctx.closePath()
                        ctx.clip()
                        if (isImageLoaded(src))
                            ctx.drawImage(src, 0, 0, width, height)
                    }
                }
            }

            Item { width: 1; height: 8 }

            TextField {
                id: user
                width: 300
                placeholderText: "Username"
                text: userModel.lastUser
                color: "#ffffff"
                placeholderTextColor: "#777777"
                horizontalAlignment: TextInput.AlignHCenter
                background: Rectangle { radius: 8; color: "#111111"; border.color: user.activeFocus ? "#ffffff" : "#444444" }
            }
            TextField {
                id: pass
                width: 300
                placeholderText: "Password"
                echoMode: TextInput.Password
                focus: true
                color: "#ffffff"
                placeholderTextColor: "#777777"
                horizontalAlignment: TextInput.AlignHCenter
                background: Rectangle { radius: 8; color: "#111111"; border.color: pass.activeFocus ? "#ffffff" : "#444444" }
                onAccepted: sddm.login(user.text, pass.text, sessionModel.lastIndex)
            }
            Button {
                id: loginButton
                width: 300; height: 40
                onClicked: sddm.login(user.text, pass.text, sessionModel.lastIndex)
                contentItem: Text {
                    text: "Log in"
                    color: "#000000"
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    radius: 8
                    color: loginButton.down ? "#bbbbbb" : (loginButton.hovered ? "#dddddd" : "#ffffff")
                }
            }
            Text {
                id: msg
                width: 300
                visible: text !== ""
                horizontalAlignment: Text.AlignHCenter
                color: "#ff5c5c"
            }
        }
    }

    Connections {
        target: sddm
        function onLoginFailed() { msg.text = "Login failed"; pass.text = "" }
    }
}
