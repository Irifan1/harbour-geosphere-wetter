# JollaWetter

Eine kleine Web-App (PWA) für das Jollaphone (Sailfish OS), die die **aktuellen Messwerte der Wetterstationen von Geosphere Austria** anzeigt.

## Datenquelle

- Endpoint: `https://dataset.api.hub.geosphere.at/v1/station/current/tawes-v1-10min`
- TAWES-Stationsdaten (Rohdaten), 10-Minuten-Auflösung, Echtzeit
- Lizenz: CC BY 4.0 – [data.hub.geosphere.at](https://data.hub.geosphere.at)

## Angezeigte Messwerte

Lufttemperatur, relative Feuchte, Windrichtung/-geschwindigkeit (m/s und km/h) inkl. Böen, Niederschlag der letzten 10 Minuten, reduzierter Luftdruck, Globalstrahlung.

## Funktionen

- Stationssuche über alle aktiven TAWES-Stationen in Österreich
- Favoriten (werden lokal im Browser gespeichert, Standard: WIEN/HOHE WARTE)
- Automatische Aktualisierung alle 60 Sekunden, manueller Refresh-Button
- Installierbar als App („Zum Startbildschirm hinzufügen")
- Service Worker: API-Antworten werden gecacht, App-Shell funktioniert offline

## Installation auf dem Jollaphone

1. Die drei Dateien (`index.html`, `manifest.webmanifest`, `sw.js`) auf einem Webserver/Webspace bereitstellen (HTTPS oder localhost erforderlich für Service Worker und „Zum Startbildschirm hinzufügen").
2. Im Sailfish-Browser die URL öffnen.
3. Über das Browser-Menü „Zum Startbildschirm hinzufügen" wählen – die App erscheint als Icon und startet im Standalone-Modus.

## Lokaler Test

```bash
cd jollaphone-wetter-app
python3 -m http.server 8000
# Browser: http://localhost:8000
```
