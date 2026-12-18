import QtQuick 2.0
import QtQuick 2.0
import Sailfish.Silica 1.0
import QtQuick.LocalStorage 2.0
import "../stations.js" as StationData

Page {
    id: page

    property string apiBase: settingsGet("apiBase", "https://dataset.api.hub.geosphere.at/v1/station/current/tawes-v1-10min")
    property string currentStation: settingsGet("station", "11035")
    property var favorites: settingsGet("favorites", ["11035"])
    property var stations: []
    property var histPoints: []
    property string statusText: ""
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

    function settingsSet(key, val) {
        if (!db) db = LocalStorage.openDatabaseSync("JollaWetter", "1.0", "JollaWetter settings", 100000)
        db.transaction(function (tx) {
            tx.executeSql("CREATE TABLE IF NOT EXISTS settings (key TEXT UNIQUE, value TEXT)")
            tx.executeSql("INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)", [key, JSON.stringify(val)])
        })
    }

    function apiGet(url, cb) {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function () {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200) {
                    try {
                        cb(null, JSON.parse(xhr.responseText))
                    } catch (e) {
                        cb("Parse-Fehler: " + e, null)
                    }
                } else if (xhr.status === 0) {
                    cb("Netzwerkfehler – API nicht erreichbar (Internet/TLS/Zertifikat?)", null)
                } else {
                    cb("HTTP " + xhr.status, null)
                }
            }
        }
        xhr.open("GET", url)
        xhr.send()
    }

    function stationById(id) {
        for (var i = 0; i < stations.length; i++) {
            if (stations[i].id === id) return stations[i]
        }
        return null
    }

    function filteredStations() {
        var f = searchField.text.trim().toLowerCase()
        var out = []
        for (var i = 0; i < stations.length; i++) {
            var s = stations[i]
            if (s.is_active === false) continue
            if (!f || s.name.toLowerCase().indexOf(f) !== -1 || (s.state || "").toLowerCase().indexOf(f) !== -1) {
                out.push(s)
            }
        }
        out.sort(function (a, b) { return a.name.localeCompare(b.name) })
        if (out.length > 300) out = out.slice(0, 300)
        return out
    }

    function loadStations() {
        apiGet(apiBase + "/metadata", function (err, meta) {
            if (err) console.warn("Metadaten nicht ladbar: " + err + " – Fallback auf eingebettete Liste")
            if (!err && meta && meta.stations && meta.stations.length) {
                stations = meta.stations
                statusText = stations.length + " aktive Stationen geladen."
            } else {
                stations = StationData.STATIONS
                statusText = stations.length + " Stationen geladen (eingebettete Liste – API-Metadaten nicht erreichbar)."
            }
            stationList.model = filteredStations()
        })
    }

    function selectStation(id) {
        currentStation = id
        settingsSet("station", id)
        searchField.text = ""
        refreshAll()
    }

    function addFavorite() {
        if (favorites.indexOf(currentStation) === -1) {
            favorites = favorites.concat([currentStation])
            settingsSet("favorites", favorites)
        }
    }

    function fmt(v, digits) {
        if (v === null || v === undefined || isNaN(Number(v))) return "–"
        return Number(v).toFixed(digits === undefined ? 1 : digits)
    }

    function fmtTime(iso) {
        if (!iso) return ""
        var d = new Date(iso)
        if (isNaN(d.getTime())) return iso
        return Qt.formatTime(d, "HH:mm") + " Uhr"
    }

    function isoMinute(d) {
        return d.toISOString().replace(/\.\d+Z$/, "Z")
    }

    function loadWeather() {
        statusText = "Lade aktuelle Messwerte …"
        var url = apiBase + "?parameters=TL,RF,DD,FF,FFX,RR,PRED,GLOW&station_ids=" + encodeURIComponent(currentStation)
        apiGet(url, function (err, json) {
            if (err) {
                statusText = "Messwerte: " + err
                return
            }
            var f = json && json.features && json.features.length ? json.features[0] : null
            if (!f) {
                statusText = "Keine Daten für Station " + currentStation
                return
            }
            var topTs = (json && json.timestamps) || []
            var P = f.properties.parameters
            function last(pname) {
                var p = P[pname]
                if (!p || !p.data || !p.data.length) return null
                var i = p.data.length - 1
                var ts = p.timestamps || topTs
                return { value: p.data[i], time: ts && ts[i] ? ts[i] : null }
            }
            var tl = last("TL")
            var rf = last("RF")
            var dd = last("DD")
            var ff = last("FF")
            var ffx = last("FFX")
            var rr = last("RR")
            var pred = last("PRED")
            var glow = last("GLOW")
            var t = (tl && tl.time) || (rf && rf.time) || ""
            tempValue.text = tl ? fmt(tl.value) + " °C" : "–"
            tempSub.text = tl ? "Messzeit: " + fmtTime(tl.time) : ""
            humValue.text = rf ? fmt(rf.value, 0) + " %" : "–"
            windValue.text = ff ? fmt(ff.value) + " m/s (" + Math.round(ff.value * 3.6) + " km/h)" : "–"
            windSub.text = (ffx ? "Böen: " + Math.round(ffx.value * 3.6) + " km/h" : "") +
                           (dd ? (ffx ? " · " : "") + "Richtung " + Math.round(dd.value) + "°" : "")
            rainValue.text = rr ? fmt(rr.value, 1) + " mm" : "–"
            presValue.text = pred ? fmt(pred.value, 1) + " hPa" : "–"
            sunValue.text = glow ? fmt(glow.value, 0) + " W/m²" : "–"
            var st = stationById(currentStation)
            stationLabel.text = st ? st.name + (st.state ? " (" + st.state + ")" : "") : "Station " + currentStation
            statusText = "Aktualisiert: " + fmtTime(t) + (st ? " · " + st.name : "")
            if (tl) {
                settingsSet("lastTemp", fmt(tl.value) + " °C")
                settingsSet("lastStation", st ? st.name : currentStation)
            }
        })
    }

    function loadHistory() {
        var end = new Date()
        var start = new Date(end.getTime() - 6 * 3600 * 1000)
        var histApi = apiBase.replace("/current/", "/historical/")
        var url = histApi + "?parameters=TL&station_ids=" + encodeURIComponent(currentStation) +
                  "&start=" + isoMinute(start) + "&end=" + isoMinute(end)
        apiGet(url, function (err, json) {
            if (err) {
                chartStatus.text = "Verlauf nicht ladbar: " + err
                histPoints = []
                chart.requestPaint()
                return
            }
            var ts = (json && json.timestamps) || []
            var f = json && json.features && json.features.length ? json.features[0] : null
            var data = f && f.properties.parameters.TL ? f.properties.parameters.TL.data : null
            var pts = []
            if (data) {
                for (var i = 0; i < data.length; i++) {
                    if (data[i] === null || !ts[i]) continue
                    var d = new Date(ts[i])
                    if (isNaN(d.getTime())) continue
                    pts.push({ t: d, v: Number(data[i]) })
                }
            }
            histPoints = pts
            if (pts.length) {
                var vals = pts.map(function (p) { return p.v })
                var mn = Math.min.apply(null, vals)
                var mx = Math.max.apply(null, vals)
                chartStatus.text = pts.length + " Werte (10 min) · min " + mn.toFixed(1) + " °C · max " + mx.toFixed(1) + " °C"
            } else {
                chartStatus.text = "Keine Verlaufsdaten verfügbar."
            }
            chart.requestPaint()
        })
    }

    function refreshAll() {
        loadWeather()
        loadHistory()
    }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: col.height

        PullDownMenu {
            MenuItem {
                text: "Aktualisieren"
                onClicked: refreshAll()
            }
        }

        Column {
            id: col
            width: parent.width
            spacing: Theme.paddingMedium

            PageHeader {
                title: "JollaWetter"
            }

            SearchField {
                id: searchField
                width: parent.width
                placeholderText: "Station suchen (z. B. Wien, Graz, Linz …)"
                onTextChanged: stationList.model = filteredStations()
            }

            Flow {
                width: parent.width
                spacing: Theme.paddingSmall
                Repeater {
                    model: favorites
                    delegate: Button {
                        text: {
                            var s = stationById(modelData)
                            return s ? s.name : modelData
                        }
                        onClicked: selectStation(modelData)
                    }
                }
                Button {
                    text: "+ Favorit"
                    onClicked: addFavorite()
                }
            }

            ListView {
                id: stationList
                width: parent.width
                height: Math.min(contentHeight, 5 * Theme.itemSizeSmall)
                interactive: false
                clip: true
                model: []
                delegate: BackgroundItem {
                    height: Theme.itemSizeSmall
                    Label {
                        x: Theme.horizontalPageMargin
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.name + " (" + (modelData.state || "?") +
                              (modelData.altitude !== undefined && modelData.altitude !== null ? ", " + Math.round(modelData.altitude) + " m" : "") + ")"
                        color: highlighted ? Theme.highlightColor : Theme.primaryColor
                        truncationMode: TruncationMode.Fade
                    }
                    onClicked: selectStation(modelData.id)
                }
            }

            Label {
                id: stationLabel
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                font.pixelSize: Theme.fontSizeLarge
                font.bold: true
                truncationMode: TruncationMode.Fade
            }

            Grid {
                columns: 2
                width: parent.width
                spacing: Theme.paddingSmall

                Rectangle {
                    width: (parent.width - Theme.paddingSmall) / 2
                    height: cardCol1.height + 2 * Theme.paddingMedium
                    color: Theme.rgba(Theme.highlightBackgroundColor, 0.15)
                    radius: Theme.paddingSmall
                    border.color: Theme.rgba(Theme.highlightColor, 0.3)
                    Column {
                        id: cardCol1
                        anchors.centerIn: parent
                        spacing: 2
                        Label { text: "🌡️"; font.pixelSize: Theme.fontSizeLarge; anchors.horizontalCenter: parent.horizontalCenter }
                        Label { text: "Lufttemperatur"; font.pixelSize: Theme.fontSizeExtraSmall; color: Theme.secondaryColor; anchors.horizontalCenter: parent.horizontalCenter }
                        Label { id: tempValue; text: "–"; font.pixelSize: Theme.fontSizeLarge; font.bold: true; anchors.horizontalCenter: parent.horizontalCenter }
                        Label { id: tempSub; text: ""; font.pixelSize: Theme.fontSizeExtraSmall; color: Theme.secondaryColor; anchors.horizontalCenter: parent.horizontalCenter }
                    }
                }
                Rectangle {
                    width: (parent.width - Theme.paddingSmall) / 2
                    height: cardCol2.height + 2 * Theme.paddingMedium
                    color: Theme.rgba(Theme.highlightBackgroundColor, 0.15)
                    radius: Theme.paddingSmall
                    border.color: Theme.rgba(Theme.highlightColor, 0.3)
                    Column {
                        id: cardCol2
                        anchors.centerIn: parent
                        spacing: 2
                        Label { text: "💧"; font.pixelSize: Theme.fontSizeLarge; anchors.horizontalCenter: parent.horizontalCenter }
                        Label { text: "Rel. Feuchte"; font.pixelSize: Theme.fontSizeExtraSmall; color: Theme.secondaryColor; anchors.horizontalCenter: parent.horizontalCenter }
                        Label { id: humValue; text: "–"; font.pixelSize: Theme.fontSizeLarge; font.bold: true; anchors.horizontalCenter: parent.horizontalCenter }
                    }
                }
                Rectangle {
                    width: (parent.width - Theme.paddingSmall) / 2
                    height: cardCol3.height + 2 * Theme.paddingMedium
                    color: Theme.rgba(Theme.highlightBackgroundColor, 0.15)
                    radius: Theme.paddingSmall
                    border.color: Theme.rgba(Theme.highlightColor, 0.3)
                    Column {
                        id: cardCol3
                        anchors.centerIn: parent
                        spacing: 2
                        Label { text: "🍃"; font.pixelSize: Theme.fontSizeLarge; anchors.horizontalCenter: parent.horizontalCenter }
                        Label { text: "Wind"; font.pixelSize: Theme.fontSizeExtraSmall; color: Theme.secondaryColor; anchors.horizontalCenter: parent.horizontalCenter }
                        Label { id: windValue; text: "–"; font.pixelSize: Theme.fontSizeLarge; font.bold: true; anchors.horizontalCenter: parent.horizontalCenter }
                        Label { id: windSub; text: ""; font.pixelSize: Theme.fontSizeExtraSmall; color: Theme.secondaryColor; anchors.horizontalCenter: parent.horizontalCenter }
                    }
                }
                Rectangle {
                    width: (parent.width - Theme.paddingSmall) / 2
                    height: cardCol4.height + 2 * Theme.paddingMedium
                    color: Theme.rgba(Theme.highlightBackgroundColor, 0.15)
                    radius: Theme.paddingSmall
                    border.color: Theme.rgba(Theme.highlightColor, 0.3)
                    Column {
                        id: cardCol4
                        anchors.centerIn: parent
                        spacing: 2
                        Label { text: "🌧️"; font.pixelSize: Theme.fontSizeLarge; anchors.horizontalCenter: parent.horizontalCenter }
                        Label { text: "Niederschlag (10 min)"; font.pixelSize: Theme.fontSizeExtraSmall; color: Theme.secondaryColor; anchors.horizontalCenter: parent.horizontalCenter }
                        Label { id: rainValue; text: "–"; font.pixelSize: Theme.fontSizeLarge; font.bold: true; anchors.horizontalCenter: parent.horizontalCenter }
                    }
                }
                Rectangle {
                    width: (parent.width - Theme.paddingSmall) / 2
                    height: cardCol5.height + 2 * Theme.paddingMedium
                    color: Theme.rgba(Theme.highlightBackgroundColor, 0.15)
                    radius: Theme.paddingSmall
                    border.color: Theme.rgba(Theme.highlightColor, 0.3)
                    Column {
                        id: cardCol5
                        anchors.centerIn: parent
                        spacing: 2
                        Label { text: "🔽"; font.pixelSize: Theme.fontSizeLarge; anchors.horizontalCenter: parent.horizontalCenter }
                        Label { text: "Luftdruck (red.)"; font.pixelSize: Theme.fontSizeExtraSmall; color: Theme.secondaryColor; anchors.horizontalCenter: parent.horizontalCenter }
                        Label { id: presValue; text: "–"; font.pixelSize: Theme.fontSizeLarge; font.bold: true; anchors.horizontalCenter: parent.horizontalCenter }
                    }
                }
                Rectangle {
                    width: (parent.width - Theme.paddingSmall) / 2
                    height: cardCol6.height + 2 * Theme.paddingMedium
                    color: Theme.rgba(Theme.highlightBackgroundColor, 0.15)
                    radius: Theme.paddingSmall
                    border.color: Theme.rgba(Theme.highlightColor, 0.3)
                    Column {
                        id: cardCol6
                        anchors.centerIn: parent
                        spacing: 2
                        Label { text: "☀️"; font.pixelSize: Theme.fontSizeLarge; anchors.horizontalCenter: parent.horizontalCenter }
                        Label { text: "Globalstrahlung"; font.pixelSize: Theme.fontSizeExtraSmall; color: Theme.secondaryColor; anchors.horizontalCenter: parent.horizontalCenter }
                        Label { id: sunValue; text: "–"; font.pixelSize: Theme.fontSizeLarge; font.bold: true; anchors.horizontalCenter: parent.horizontalCenter }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: chartColumn.height + 2 * Theme.paddingMedium
                color: Theme.rgba(Theme.highlightBackgroundColor, 0.15)
                radius: Theme.paddingSmall
                border.color: Theme.rgba(Theme.highlightColor, 0.3)

                Column {
                    id: chartColumn
                    anchors {
                        left: parent.left
                        right: parent.right
                        top: parent.top
                        margins: Theme.paddingMedium
                    }
                    spacing: Theme.paddingSmall

                    Label {
                        text: "🌡️ Temperaturverlauf – letzte 6 Stunden"
                        font.pixelSize: Theme.fontSizeSmall
                        font.bold: true
                    }
                    Canvas {
                        id: chart
                        width: parent.width
                        height: 180
                        property var points: page.histPoints
                        onPointsChanged: requestPaint()
                        onPaint: {
                            var ctx = getContext("2d")
                            var w = width
                            var h = height
                            ctx.clearRect(0, 0, w, h)
                            var pts = points
                            if (!pts || !pts.length) return
                            var padL = 38, padR = 10, padT = 8, padB = 20
                            var iw = w - padL - padR
                            var ih = h - padT - padB
                            var vals = pts.map(function (p) { return p.v })
                            var mn = Math.min.apply(null, vals)
                            var mx = Math.max.apply(null, vals)
                            if (mn === mx) { mn -= 1; mx += 1 }
                            var pad = (mx - mn) * 0.15
                            mn -= pad
                            mx += pad
                            var t0 = pts[0].t.getTime()
                            var t1 = pts[pts.length - 1].t.getTime()
                            if (t1 <= t0) t1 = t0 + 1
                            function X(p) { return padL + (p.t.getTime() - t0) / (t1 - t0) * iw }
                            function Y(p) { return padT + ih - (p.v - mn) / (mx - mn) * ih }
                            ctx.strokeStyle = Theme.rgba(Theme.highlightColor, 0.25)
                            ctx.fillStyle = Theme.secondaryColor
                            ctx.lineWidth = 1
                            ctx.font = "10px sans-serif"
                            ctx.textAlign = "right"
                            var i, v, y, x, t
                            for (i = 0; i <= 3; i++) {
                                v = mn + (mx - mn) * i / 3
                                y = padT + ih - (v - mn) / (mx - mn) * ih
                                ctx.beginPath()
                                ctx.moveTo(padL, y)
                                ctx.lineTo(w - padR, y)
                                ctx.stroke()
                                ctx.fillText(v.toFixed(1) + "°", padL - 5, y + 3)
                            }
                            ctx.textAlign = "center"
                            for (i = 0; i <= 4; i++) {
                                t = new Date(t0 + (t1 - t0) * i / 4)
                                x = padL + (t.getTime() - t0) / (t1 - t0) * iw
                                ctx.fillText(Qt.formatTime(t, "HH:mm"), x, h - 6)
                            }
                            ctx.beginPath()
                            for (i = 0; i < pts.length; i++) {
                                var px = X(pts[i])
                                var py = Y(pts[i])
                                if (i === 0) ctx.moveTo(px, py)
                                else ctx.lineTo(px, py)
                            }
                            ctx.strokeStyle = Theme.highlightColor
                            ctx.lineWidth = 2
                            ctx.stroke()
                            ctx.lineTo(X(pts[pts.length - 1]), padT + ih)
                            ctx.lineTo(X(pts[0]), padT + ih)
                            ctx.closePath()
                            ctx.fillStyle = Theme.rgba(Theme.highlightColor, 0.15)
                            ctx.fill()
                            var lp = pts[pts.length - 1]
                            ctx.beginPath()
                            ctx.arc(X(lp), Y(lp), 3.5, 0, Math.PI * 2)
                            ctx.fillStyle = Theme.highlightColor
                            ctx.fill()
                        }
                    }
                    Label {
                        id: chartStatus
                        text: ""
                        font.pixelSize: Theme.fontSizeExtraSmall
                        color: Theme.secondaryColor
                    }
                }
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                text: statusText
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.secondaryColor
                wrapMode: Text.Wrap
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                text: "Daten: Geosphere Austria – TAWES, 10-Minuten-Werte (CC BY 4.0). Automatische Aktualisierung alle 60 s."
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.secondaryColor
                wrapMode: Text.Wrap
            }
        }
    }

    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: refreshAll()
    }

    Component.onCompleted: {
        console.log("JollaWetter starting, apiBase=" + apiBase)
        try {
            loadStations()
            refreshAll()
        } catch (e) {
            console.error("JollaWetter startup error: " + e)
            statusText = "Startfehler: " + e
        }
    }
}
