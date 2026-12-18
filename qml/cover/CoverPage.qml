import QtQuick 2.0
import Sailfish.Silica 1.0
import QtQuick.LocalStorage 2.0

CoverBackground {
    property var db: null

    function settingsGet(key, def) {
        if (!db) db = LocalStorage.openDatabaseSync("JollaWetter", "1.0", "JollaWetter settings", 100000)
        var val = def
        db.transaction(function (tx) {
            tx.executeSql("CREATE TABLE IF NOT EXISTS settings (key TEXT UNIQUE, value TEXT)")
            var rs = tx.executeSql("SELECT value FROM settings WHERE key=?", [key])
            if (rs.rows.length > 0) val = JSON.parse(rs.rows.item(0).value)
        })
        return val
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
            text: settingsGet("lastStation", "–")
            font.pixelSize: Theme.fontSizeSmall
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: settingsGet("lastTemp", "–")
            font.pixelSize: Theme.fontSizeHuge
            font.bold: true
        }
    }
}
