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

## Installation am Handy – Schritt für Schritt

### Variante 1 (einfach): Fertige RPM herunterladen und installieren

Die fertige RPM liegt als GitHub-Release und im Repo unter `releases/`:

- **Direkt-Download (am Telefon öffnen):**
  `https://raw.githubusercontent.com/Irifan1/harbour-geosphere-wetter/main/releases/harbour-geosphere-wetter-1.0.2-1.noarch.rpm`
- Oder im Repo: [`releases/harbour-geosphere-wetter-1.0.2-1.noarch.rpm`](releases/harbour-geosphere-wetter-1.0.2-1.noarch.rpm) (ältere Versionen ebenfalls unter `releases/`)

Die RPM ist `noarch` (reine QML-App, Start via `sailfish-qml`) und passt damit auf alle Geräte (armv7hl und aarch64).

1. Link am **Jollaphone im Browser öffnen** → Download (liegt danach in `~/Downloads`).
2. **Terminal öffnen** (z. B. „Terminal" aus dem Jolla Store) und:
   ```bash
   devel-su                      # Entwicklermodus-Passwort (Einstellungen → System → Entwicklermodus)
   pkcon install-local --allow-reinstall ~/Downloads/harbour-geosphere-wetter-1.0.2-1.noarch.rpm
   ```
3. **„JollaWetter"** antippen – fertig. Station oben suchen, „+ Favorit" drücken.

### Variante 2: RPM selbst bauen (mit Sailfish SDK)

### Voraussetzungen

1. **PC mit Sailfish SDK** installiert: [Sailfish SDK installieren](https://sailfishos.org/develop/docs/sailfish-sdk/installation/) (Linux/Windows/macOS).
2. **Jollaphone und PC im selben WLAN.**
3. Auf dem Telefon später **Entwicklermodus** aktivieren.

### Schritt 1: RPM auf dem PC bauen

```bash
git clone https://github.com/Irifan1/harbour-geosphere-wetter.git
cd harbour-geosphere-wetter
# reine QML-App als noarch-RPM (einfachste Variante, kein SDK-Target noetig):
rpmbuild -bb rpm/harbour-geosphere-wetter-noarch.spec
# oder klassisch mit Sailfish SDK (arch-spezifisch, mit kompiliertem Starter):
mb2 -t SailfishOS-latest -s rpm/harbour-geosphere-wetter.yaml -o .
```

- Die noarch-RPM liegt danach unter `RPMS/noarch/harbour-geosphere-wetter-1.0.0-1.noarch.rpm`.
- **Architektur (nur klassische Variante):** Auf dem Telefon `uname -m` prüfen (Terminal/SSH). Ergebnis `aarch64` → Ziel `SailfishOS-latest` (default) oder explizit `SailfishOS-latest-aarch64`; Ergebnis `armv7hl` (z. B. Jolla 1, Jolla C) → `mb2 -t SailfishOS-latest-armv7hl -s rpm/harbour-geosphere-wetter.yaml -o .`

### Schritt 2: Entwicklermodus am Telefon aktivieren

1. **Einstellungen → System → Entwicklermodus** öffnen und einschalten.
2. Dort erscheint ein **Passwort** für den Benutzer `nemo` – notieren.
3. Unter **Einstellungen → WLAN** (aktuelles Netzwerk) die **IP-Adresse des Telefons** ablesen, z. B. `192.168.1.50`.

### Schritt 3: RPM auf das Telefon übertragen (Variante A: scp vom PC)

```bash
scp harbour-geosphere-wetter-1.0.0-1.*.rpm nemo@192.168.1.50:/home/nemo/
# Passwort aus Schritt 2 eingeben
```

**Variante B (USB):** USB-Kabel anstecken, Datei am PC ins Telefon kopieren (MTP), landet meist unter `/home/nemo/Downloads/`.

### Schritt 4: RPM installieren

**Per SSH vom PC:**

```bash
ssh nemo@192.168.1.50
devel-su                       # Passwort aus Schritt 2
pkcon install-local /home/nemo/harbour-geosphere-wetter-1.0.0-1.*.rpm
```

**Oder direkt am Telefon:** Terminal-App öffnen (z. B. „Terminal" aus dem Jolla Store/OpenRepos) und:

```bash
devel-su
pkcon install-local ~/harbour-geosphere-wetter-1.0.0-1.*.rpm
```

Erfolgsmeldung: `Install completed` bzw. `OK`. Die App erscheint sofort als **„JollaWetter"** im App-Grid.

### Schritt 5: App erstmals starten und einrichten

1. Icon **JollaWetter** antippen.
2. Oben ins Suchfeld einen Ort eingeben (z. B. „Wien“, „Graz“, „Innsbruck"), Station antippen.
3. Auf **„+ Favorit"** tippen, um die Station zu merken.
4. Messwerte und Temperatur-Diagramm laden automatisch und aktualisieren alle 60 s. Zum Sofort-Neuladen oben ins Menü ziehen → **„Aktualisieren"**.

### Deinstallieren / aktualisieren

```bash
devel-su
pkcon remove harbour-geosphere-wetter          # deinstallieren
pkcon install-local --allow-reinstall harbour-geosphere-wetter-1.0.1-1.*.rpm   # neue Version
```

### Fehlerbehebung

- **`pkcon` meldet fehlende Abhängigkeiten:** zuerst `devel-su pkcon refresh` ausführen und erneut versuchen.
- **„not enough space“:** `devel-su pkcon clean` räumt alte Paketcache auf.
- **Falsche Architektur („not compatible“):** mit `uname -m` prüfen und RPM für `armv7hl` bzw. `aarch64` neu bauen (siehe Schritt 1).
- **App startet nicht / stürzt ab:** über SSH ausführen und Log lesen:
  ```bash
  ssh nemo@192.168.1.50
  harbour-geosphere-wetter          # Fehlermeldungen im Terminal
  devel-su journalctl | grep -i harbour
  ```
- **App zeigt nur ein weißes Fenster:** Das bedeutet meist, dass die QML-Seite nicht geladen wurde. Exakte Ursache im Journal auslesen:
  ```bash
  devel-su journalctl -b | grep -iE "harbour-geosphere|qml|silica" | tail -40
  ```
  oder direkt mit sichtbarer Fehlerausgabe starten (Ctrl+C beendet):
  ```bash
  sailfish-qml /usr/share/harbour-geosphere-wetter/qml/harbour-geosphere-wetter.qml
  ```
  Häufige Ursachen: fehlendes Silica-QML-Modul (`devel-su pkcon install sailfishsilica-qt5`), Dateirechte, voller Speicher. App nach der Fehlerbehebung neu installieren (`pkcon install-local --allow-reinstall …`) und Gerät ggf. neu starten.
- **Keine Messwerte (Netzwerkfehler):** Internetverbindung prüfen. Die native App nutzt den System-CA-Speicher – auf aktuellen Sailfish-Versionen wird das Geosphere-Zertifikat akzeptiert. Falls doch abgelehnt: System aktualisieren (`devel-su pkcon refresh && devel-su pkcon update`).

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
