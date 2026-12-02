import QtQuick

Item {
    property color color
    Image {
        anchors.fill: parent
        source: "file:///etc/mayflower-boot/logo.png"
        fillMode: Image.PreserveAspectFit
        cache: false
    }
}
