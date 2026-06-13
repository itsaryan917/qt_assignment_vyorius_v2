#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QIcon>
#include "TableManager.h"

int main(int argc, char *argv[])
{
    QCoreApplication::setAttribute(Qt::AA_EnableHighDpiScaling);
    QGuiApplication app(argc, argv);

    // Task 1: Replace default QGC icon with Vyorius eagle logo
    app.setWindowIcon(QIcon(":/resources/vyorius_logo.png"));
    app.setApplicationName("Vyorius GCS");
    app.setOrganizationName("Vyorius Robotics");

    TableManager tableManager;

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("tableManager", &tableManager);

    const QUrl url(QStringLiteral("qrc:/qml/main.qml"));
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated,
        &app, [url](QObject *obj, const QUrl &objUrl) {
            if (!obj && url == objUrl) QCoreApplication::exit(-1);
        }, Qt::QueuedConnection);

    engine.load(url);
    return app.exec();
}
