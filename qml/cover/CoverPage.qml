import QtQuick 2.0
import Sailfish.Silica 1.0
import Qt.labs.settings 1.0

CoverBackground {
    Settings {
        id: settings
        category: "jollawetter"
    }

    Column {
        anchors.centerIn: parent
        spacing: Theme.paddingSmall
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "JollaWetter"
            font.pixelSize: Theme.fontSizeMedium
            color: Theme.secondaryHighlightColor
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: settings.value("lastStation", "–")
            font.pixelSize: Theme.fontSizeSmall
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: settings.value("lastTemp", "–")
            font.pixelSize: Theme.fontSizeHuge
            font.bold: true
        }
    }
}
