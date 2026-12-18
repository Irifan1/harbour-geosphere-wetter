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

## Installation auf dem Jollaphone – Schritt für Schritt

### Variante A: Über GitHub Pages (empfohlen, kostenlos)

1. **GitHub Pages aktivieren**
   - Auf GitHub das Repo `Irifan1/harbour-geosphere-wetter` öffnen.
   - `Settings` → `Pages` (linke Seitenleiste).
   - Bei `Build and deployment` unter `Branch` den Branch **`main`** und als Ordner **`/(root)`** auswählen.
   - Auf `Save` klicken. Nach 1–2 Minuten erscheint oben: „Your site is live at `https://irifan1.github.io/harbour-geosphere-wetter/`".
2. **URL auf dem Jollaphone öffnen**
   - Am Jollaphone den **Sailfish-Browser** starten.
   - Die Adresse `https://irifan1.github.io/harbour-geosphere-wetter/` eingeben und laden. Beim ersten Laden dauert es kurz, bis die Stationsliste von Geosphere Austria geladen ist.
3. **Als App zum Startbildschirm hinzufügen**
   - Im Browser-Menü (⋮ bzw. nach unten wischen) den Eintrag **„Zum Startbildschirm hinzufügen"** (bzw. „Add to home screen") antippen.
   - Name bestätigen → es erscheint ein neues Icon „JollaWetter" am Startbildschirm.
4. **App starten & nutzen**
   - Icon antippen: Die App startet im eigenen Fenster ohne Browser-Adressleiste (Standalone-Modus).
   - Oben über das Suchfeld eine Station eingeben (z. B. „Graz“, „Linz“, „Klagenfurt"), in der Liste antippen.
   - Mit „+ Favorit" weitere Stationen merken und über die Chips oben direkt umschalten.
   - Die Werte aktualisieren automatisch alle 60 Sekunden; „↻ Aktualisieren" lädt sofort neu.

### Variante B: Selbst hosten ( eigener Webspace / Raspberry Pi / NAS)

1. Die Dateien `index.html`, `manifest.webmanifest`, `sw.js` in ein Verzeichnis auf dem Server kopieren, das per **HTTPS** erreichbar ist (Service Worker und Installation funktionieren nur mit HTTPS oder `localhost`).
2. Sicherstellen, dass der Server die Dateiendungen korrekt ausliefert (`.webmanifest` als `application/manifest+json` – bei Apache/nginx ggf. MIME-Typ ergänzen; die App funktioniert aber auch ohne korrekten MIME-Typ).
3. Dann wie in Variante A, Schritt 2–4: URL im Sailfish-Browser öffnen und zum Startbildschirm hinzufügen.

### Variante C: Nur lokal testen (ohne Telefon)

```bash
git clone https://github.com/Irifan1/harbour-geosphere-wetter.git
cd harbour-geosphere-wetter
python3 -m http.server 8000
# Browser am PC: http://localhost:8000
```

## Bedienung der App

| Element | Funktion |
|---|---|
| Suchfeld | Filtert die Stationsliste nach Name oder Bundesland |
| Stationsliste | Tippen wählt die aktive Station |
| Favoriten-Chips | Schneller Wechsel zwischen gemerkten Stationen; „+ Favorit" merkt die aktuelle |
| ↻ Aktualisieren | Sofortiges Neuladen der Messwerte |
| Karten | Temperatur, Feuchte, Wind (Pfeil = Richtung, Böen in km/h), Niederschlag 10 min, Luftdruck, Globalstrahlung |

## Fehlerbehebung

- **„Stationsliste konnte nicht geladen werden"**: Internetverbindung prüfen; die API von Geosphere Austria ist unter `dataset.api.hub.geosphere.at` erreichbar. Ggf. WLAN/Mobilfunk wechseln und neu laden.
- **Keine Messwerte / „–"**: Station neu wählen; manche Stationen melden einzelne Parameter nicht (z. B. Globalstrahlung nicht überall verfügbar).
- **App-Icon erscheint nicht**: Seite muss über **HTTPS** geladen werden und mindestens einmal vollständig geladen sein, bevor „Zum Startbildschirm hinzufügen" angeboten wird.
- **Alte Version nach Update**: Im Browser-Cache die Seite neu laden (lange auf ↻ halten bzw. Browser-App-Daten löschen); der Service Worker aktualisiert sich automatisch beim nächsten Laden.

## Datenquelle & Lizenz

- Daten: Geosphere Austria, TAWES-Stationen, 10-Minuten-Rohdaten (Echtzeit), CC BY 4.0
- API-Dokumentation: [dataset.api.hub.geosphere.at/v1/docs](https://dataset.api.hub.geosphere.at/v1/docs/)
- Datenportal: [data.hub.geosphere.at](https://data.hub.geosphere.at)
