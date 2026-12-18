TARGET = harbour-geosphere-wetter

CONFIG += c++11 sailfishapp

QT += qml quick

SOURCES += src/main.cpp

OTHER_FILES += \
    qml/harbour-geosphere-wetter.qml \
    qml/pages/MainPage.qml \
    qml/cover/CoverPage.qml \
    qml/stations.js \
    harbour-geosphere-wetter.desktop \
    rpm/harbour-geosphere-wetter.spec \
    rpm/harbour-geosphere-wetter.yaml \
    icons/86x86/harbour-geosphere-wetter.png \
    LICENSE \
    README.md
