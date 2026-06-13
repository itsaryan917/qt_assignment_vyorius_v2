QT += core gui qml quick quickcontrols2 location positioning

CONFIG += c++17

TARGET   = VyoriusGCS
TEMPLATE = app

# ── Source files ─────────────────────────────────────────────────────────────
SOURCES += \
    cpp/main.cpp \
    cpp/TableManager.cpp

HEADERS += \
    cpp/TableManager.h

# ── QML files ────────────────────────────────────────────────────────────────
RESOURCES += resources.qrc

# Suppress deprecation warnings from Qt internals
DEFINES += QT_DEPRECATED_WARNINGS

# Default rules for deployment
qnx:  target.path = /tmp/$${TARGET}/bin
else: unix:!android: target.path = /opt/$${TARGET}/bin
!isEmpty(target.path): INSTALLS += target
