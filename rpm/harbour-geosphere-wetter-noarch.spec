Name: harbour-geosphere-wetter
Version: 1.0.2
Release: 1
Summary: Aktuelle Messwerte der Geosphere-Austria-Wetterstationen (TAWES)
License: MIT
BuildArch: noarch
URL: https://github.com/Irifan1/harbour-geosphere-wetter
Source0: %{name}-%{version}.tar.gz
Requires: sailfishsilica-qt5 >= 0.10.9

%description
JollaWetter als reine QML-App (Start via sailfish-qml, ohne kompilierten
C++-Teil). Zeigt aktuelle Messwerte (Temperatur, Feuchte, Wind, Niederschlag,
Luftdruck, Globalstrahlung) und den Temperaturverlauf der letzten 6 Stunden
der Geosphere-Austria-Wetterstationen (TAWES, 10-Minuten-Daten, CC BY 4.0).

%prep
%setup -q -n %{name}-%{version}

%build
# reine QML-App: kein Build-Schritt noetig

%install
rm -rf %{buildroot}
mkdir -p %{buildroot}/usr/share/%{name}/qml/pages \
         %{buildroot}/usr/share/%{name}/qml/cover \
         %{buildroot}/usr/share/applications \
         %{buildroot}/usr/share/icons/hicolor/86x86/apps
install -m 644 qml/harbour-geosphere-wetter.qml %{buildroot}/usr/share/%{name}/qml/
install -m 644 qml/pages/MainPage.qml           %{buildroot}/usr/share/%{name}/qml/pages/
install -m 644 qml/cover/CoverPage.qml          %{buildroot}/usr/share/%{name}/qml/cover/
install -m 644 qml/stations.js                  %{buildroot}/usr/share/%{name}/qml/
install -m 644 harbour-geosphere-wetter.desktop  %{buildroot}/usr/share/applications/
install -m 644 icons/86x86/harbour-geosphere-wetter.png %{buildroot}/usr/share/icons/hicolor/86x86/apps/harbour-geosphere-wetter.png

%files
%defattr(-,root,root,-)
/usr/share/%{name}
/usr/share/applications/harbour-geosphere-wetter.desktop
/usr/share/icons/hicolor/86x86/apps/harbour-geosphere-wetter.png
