import QtQuick 2.12
import QtQuick.Controls 2.12

Item {
    id: root
    property string title: "Create & Code"
    property string body: "Tux Paint for art, KTurtle for coding basics, TurboWarp for Scratch projects, GCompris for learning games. Ages 6-12 covered!"
    property string image: "qrc:/images/artcode.png"

    Rectangle {
        anchors.fill: parent
        color: "#1a1a2e"
    }

    Image {
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: 40
        width: 200
        height: 200
        source: image
        fillMode: Image.PreserveAspectFit
    }

    Text {
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: 260
        text: title
        font.family: "Minecraft"
        font.pixelSize: 28
        color: "#ffd700"
    }

    Text {
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: 310
        width: parent.width * 0.8
        text: body
        font.family: "Minecraft"
        font.pixelSize: 16
        color: "#e0e0e0"
        wrapMode: Text.WordWrap
        horizontalAlignment: Text.AlignHCenter
    }
}