#include <QGuiApplication>
#include <QScopedPointer>
#include <QQuickView>
#include <sailfishapp.h>

int main(int argc, char *argv[])
{
    QScopedPointer<QGuiApplication> app(SailfishApp::application(argc, argv));
    QScopedPointer<QQuickView> view(SailfishApp::createView());
    view->setSource(SailfishApp::pathTo("qml/harbour-geosphere-wetter.qml"));
    view->show();
    return app->exec();
}
