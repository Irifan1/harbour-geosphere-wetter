# JollaWetter (harbour-geosphere-wetter)

Native **Sailfish-OS-App** (Qt/QML + Silica), paketiert als **.rpm** für das Jollaphone. Sie zeigt die **aktuellen Messwerte der Wetterstationen von Geosphere Austria** (TAWES, 10-Minuten-Rohdaten, Echtzeit) inkl. **Temperaturverlauf der letzten 6 Stunden**.

> Hinweis: Die frühere Browser-Variante (PWA) liegt weiterhin im Ordner [`webapp/`](webapp/README.md).

## Funktionen

- Alle aktiven TAWES-Stationen Österreichs (~285), Suche nach Name/Bundesland
- Favoriten (persistiert über QML-Settings), Standard: WIEN/HOHE WARTE
- Messwerte: Lufttemperatur, rel. Feuchte, Wind (m/s, km/h, Böen, Richtung), Niederschlag (10 min), Luftdruck (red.), Globalstrahlung
- Temperatur-Diagramm (letzte 6 h) als QML-Canvas – ohne externe Bibliotheken
- Cover-Anzeige mit aktuellem Temperaturwert
- Automatische Aktualisierung alle 60 s, Pull-down-Menü „Aktualisieren"
- Eingebettete Stationsliste (`qml/stations.js`) als Fallback, wenn die API-Metadaten nicht erreichbar sind

## Datenquelle

- `https://dataset.api.hub.geosphere.at/v1/station/current/tawes-v1-10min` (aktuell)
- `https://dataset.api.hub.geosphere.at/v1/station/historical/tawes-v1-10min` (Verlauf, `start`/`end`)
- Lizenz: CC BY 4.0 – [data.hub.geosphere.at](https://data.hub.geosphere.at), Doku: [dataset.api.hub.geosphere.at/v1/docs](https://dataset.api.hub.geosphere.at/v1/docs/)

## RPM bauen (Sailfish SDK)

Voraussetzungen: Sailfish SDK installiert ([Installationsanleitung](https://sailfishos.org/develop/)), z. B. unter Linux.

```bash
git clone https://github.com/Irifan1/harbour-geosphere-wetter.git
cd harbour-geosphere-wetter

# Variante 1: Kommandozeile (im SDK-/Mer-Build-Environment)
mb2 -t SailfishOS-latest -s rpm/harbour-geosphere-wetter.yaml -o .
# -> RPM liegt danach im aktuellen Verzeichnis

# Variante 2: Qt Creator
# Projekt harbour-geosphere-wetter.pro öffnen, Kit "Sailfish OS" wählen, Build/Run
```

Tarball für Harbour/ OBS selbst bauen (falls mb2 ein Source-Tarball verlangt):

```bash
git archive --format=tar.gz --prefix=harbour-geosphere-wetter-1.0.0/ -o harbour-geosphere-wetter-1.0.0.tar.gz HEAD
```

## RPM auf dem Jollaphone installieren

```bash
# RPM vom PC auf das Telefon kopieren (scp), dann auf dem Gerät:
devel-su pkcon install-local /pfad/zu/harbour-geosphere-wetter-1.0.0-1.*.rpm
```

Oder über die Dateiübertragung/Jolla-Store-Entwicklermodus installieren. Danach erscheint „JollaWetter" im App-Grid.

## Hinweise

- **TLS/Zertifikat:** Die native App nutzt den systemweiten CA-Speicher von Sailfish (QtNetwork/OpenSSL). Das GEANT/HARICA-Zertifikat der API (`dataset.api.hub.geosphere.at`) wird auf aktuellen Sailfish-Versionen akzeptiert – das „NetworkError"-Problem der Browser-Variante entfällt dadurch in der Regel. Falls nicht: System aktualisieren (`devel-su pkcon refresh && pkcon update`).
- **Eigener API-Proxy:** Die API-Basis kann in `qml/pages/MainPage.qml` (Property `apiBase`, Settings-Key `apiBase`) auf einen eigenen Reverse Proxy umgestellt werden (z. B. nginx mit Let's Encrypt, siehe `webapp/README.md`).
- **Harbour-Store-Regeln:** App-Name beginnt mit `harbour-`, Quellcode offen (MIT, siehe LICENSE), Datenlizenz CC BY 4.0.

## Projektstruktur

```
harbour-geosphere-wetter.pro   qmake-Projekt (CONFIG += sailfishapp)
src/main.cpp                   Standardeinstieg via SailfishApp
harbour-geosphere-wetter.desktop
qml/harbour-geosphere-wetter.qml   ApplicationWindow (Page + Cover)
qml/pages/MainPage.qml             Hauptseite: Suche, Favoriten, Messwerte, Diagramm
qml/cover/CoverPage.qml             Cover mit Temperatur
qml/stations.js                    eingebettete Stationsliste (Fallback)
rpm/*.spec, rpm/*.yaml             RPM-Packaging (mb2)
icons/86x86/                       App-Icon
webapp/                            frühere PWA-Variante
```
