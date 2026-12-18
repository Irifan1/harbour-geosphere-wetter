Name: harbour-geosphere-wetter
Summary: Aktuelle Messwerte der Geosphere-Austria-Wetterstationen (TAWES)
Version: 1.0.3
Release: 1
Group: Applications/Internet
License: MIT
URL: https://github.com/Irifan1/harbour-geosphere-wetter
Source0: %{name}-%{version}.tar.gz
Requires: sailfishsilica-qt5 >= 0.10.9
BuildRequires:
  - pkgconfig(Qt5Core)
  - pkgconfig(Qt5Qml)
  - pkgconfig(Qt5Quick)
  - pkgconfig(sailfishapp)

%description
JollaWetter zeigt die aktuellen Messwerte (Temperatur, Feuchte, Wind,
Niederschlag, Luftdruck, Globalstrahlung) und den Temperaturverlauf der
letzten 6 Stunden der Wetterstationen von Geosphere Austria (TAWES,
10-Minuten-Daten, CC BY 4.0).

%prep
%setup -q -n %{name}-%{version}

%build
qmake -qt=5 harbour-geosphere-wetter.pro
make %{?_smp_mflags}

%install
%make_install INSTALL_ROOT=%{buildroot}

%files
%defattr(-,root,root,-)
/usr/bin/%{name}
/usr/share/%{name}
/usr/share/applications/%{name}.desktop
/usr/share/icons/hicolor/*/apps/%{name}.png
