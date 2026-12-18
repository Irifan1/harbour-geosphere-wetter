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
- Diagramm: Temperaturverlauf der letzten 6 Stunden (10-Minuten-Werte, historische API `station/historical/tawes-v1-10min`) mit Min/Max-Angabe, als Canvas ohne externe Bibliotheken
- Automatische Aktualisierung alle 60 Sekunden (Messwerte + Verlauf), manueller Refresh-Button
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

### „NetworkError when attempting to fetch the resource" beim Laden der Messwerte

**Schnelltest am Telefon:** Öffne im Sailfish-Browser direkt diese Adresse:

```
https://dataset.api.hub.geosphere.at/v1/station/current/tawes-v1-10min?parameters=TL&station_ids=11035
```

- Zeigt der Browser JSON-Daten → die API ist erreichbar, Problem gelöst sich evtl. durch Neuladen der App.
- Zeigt der Browser einen **Zertifikatsfehler** → Ursache gefunden (siehe unten).

**Ursache:** Die API `dataset.api.hub.geosphere.at` nutzt ein Zertifikat der akademischen CA-Kette (GEANT/HARICA). Ältere Sailfish-OS-Versionen haben deren Root-CA nicht im CA-Speicher des Browsers – HTTPS-Verbindungen zu diesem Host schlagen dann mit „NetworkError" fehl, während normale Seiten (z. B. github.io) problemlos laden. CORS ist **kein** Problem (die API sendet `Access-Control-Allow-Origin: *`).

**Lösung A – CA-Zertifikate am Telefon aktualisieren (braucht Entwicklermodus/root):**

```bash
devel-su
pkcon refresh
pkcon install ca-certificates
# danach Browser neu starten
```

Falls das Paket bereits installiert ist: `pkcon update ca-certificates` bzw. `pkcon update` ausführen und Browser neu starten.

**Lösung B – Reverse Proxy mit eigener Domain (empfohlen, wenn A nicht möglich):**

Ein kleiner Proxy auf einem Server mit mainstream-CA-Zertifikat (z. B. Let's Encrypt) leitet die API-Aufrufe weiter. Das Telefon spricht dann nur mit deiner Domain.

`config.js` in diesem Repo anpassen:

```js
window.JW_API_BASE = "https://deine-domain.example/api/station/current/tawes-v1-10min";
```

Beispiel **nginx**:

```nginx
location /api/ {
    proxy_pass https://dataset.api.hub.geosphere.at/v1/;
    proxy_set_header Host dataset.api.hub.geosphere.at;
    proxy_ssl_server_name on;
}
```

Beispiel **Caddy**:

```
deine-domain.example {
    reverse_proxy /api/* https://dataset.api.hub.geosphere.at/v1/*
}
```

Danach `config.js` neu laden bzw. App-Cache leeren (siehe unten).

### Weitere Fehler

- **HTTP 503 bei den Messwerten**: Die API ist vom Telefon nicht erreichbar **und** es gibt noch keinen zwischengespeicherten Wert. Sobald die Verbindung einmal steht, werden Antworten gecacht und die App zeigt auch offline zuletzt geladene Werte. Lösung siehe „NetworkError" oben (CA-Update oder Reverse Proxy).
- **Stationsliste**: Fällt automatisch auf die in der App eingebettete Datei `stations.json` (285 aktive TAWES-Stationen, Stand beim letzten Release) zurück, wenn die API-Metadaten nicht ladbar sind – die Ortsauswahl funktioniert also auch ohne API-Verbindung. Die Live-Messwerte brauchen aber weiterhin eine erreichbare API.
- **„Stationsliste konnte nicht geladen werden"**: Internetverbindung prüfen; ggf. WLAN/Mobilfunk wechseln und neu laden.
- **Keine Messwerte / „–"**: Station neu wählen; manche Stationen melden einzelne Parameter nicht (z. B. Globalstrahlung nicht überall verfügbar).
- **App-Icon erscheint nicht**: Seite muss über **HTTPS** geladen werden und mindestens einmal vollständig geladen sein, bevor „Zum Startbildschirm hinzufügen" angeboten wird.
- **Alte Version nach Update / komische Fehler nach Änderungen**: Browser-App-Daten löschen (Einstellungen → Apps → Browser → Daten löschen) oder im Browser lange auf „Neu laden" drücken; der Service Worker aktualisiert sich automatisch beim nächsten Laden. Nach Änderungen an `config.js` ggf. Service Worker in den Entwickleroptionen des Browsers deregistrieren.

## Datenquelle & Lizenz

- Daten: Geosphere Austria, TAWES-Stationen, 10-Minuten-Rohdaten (Echtzeit), CC BY 4.0
- API-Dokumentation: [dataset.api.hub.geosphere.at/v1/docs](https://dataset.api.hub.geosphere.at/v1/docs/)
- Datenportal: [data.hub.geosphere.at](https://data.hub.geosphere.at)
