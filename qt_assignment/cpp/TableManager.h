#pragma once
#include <QObject>
#include <QVariantList>

/**
 * TableManager
 * Registered as QML context property "tableManager".
 * Handles JSON import / export for the Drone Fleet table (Task 3).
 */
class TableManager : public QObject
{
    Q_OBJECT
public:
    explicit TableManager(QObject *parent = nullptr);

public slots:
    void exportJSON(const QVariantList &rows);
    void importJSON();

signals:
    void dataImported(const QVariantList &rows);
};
