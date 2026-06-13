#include "TableManager.h"
#include <QFileDialog>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QFile>
#include <QMessageBox>

TableManager::TableManager(QObject *parent) : QObject(parent) {}

void TableManager::exportJSON(const QVariantList &rows)
{
    QString path = QFileDialog::getSaveFileName(
        nullptr, "Export Drone Fleet",
        QDir::homePath() + "/drone_fleet.json",
        "JSON Files (*.json)"
    );
    if (path.isEmpty()) return;

    QJsonArray arr;
    for (const QVariant &v : rows) {
        QVariantMap m = v.toMap();
        QJsonObject obj;
        obj["rowId"]     = m["rowId"].toInt();
        obj["droneName"] = m["droneName"].toString();
        obj["operator"]  = m["operator"].toString();
        obj["status"]    = m["status"].toString();
        obj["battery"]   = m["battery"].toInt();
        arr.append(obj);
    }

    QFile f(path);
    if (f.open(QIODevice::WriteOnly | QIODevice::Text)) {
        f.write(QJsonDocument(arr).toJson(QJsonDocument::Indented));
        f.close();
        QMessageBox::information(nullptr, "Export Successful",
            QString("Exported %1 records to:\n%2").arg(rows.size()).arg(path));
    } else {
        QMessageBox::critical(nullptr, "Export Failed", "Could not write: " + path);
    }
}

void TableManager::importJSON()
{
    QString path = QFileDialog::getOpenFileName(
        nullptr, "Import Drone Fleet",
        QDir::homePath(), "JSON Files (*.json)"
    );
    if (path.isEmpty()) return;

    QFile f(path);
    if (!f.open(QIODevice::ReadOnly | QIODevice::Text)) {
        QMessageBox::critical(nullptr, "Import Failed", "Cannot open: " + path);
        return;
    }

    QJsonParseError err;
    QJsonDocument doc = QJsonDocument::fromJson(f.readAll(), &err);
    f.close();

    if (err.error != QJsonParseError::NoError || !doc.isArray()) {
        QMessageBox::critical(nullptr, "Import Failed",
            "Invalid JSON format.\n" + err.errorString());
        return;
    }

    QVariantList rows;
    for (const QJsonValue &val : doc.array()) {
        if (!val.isObject()) continue;
        QJsonObject o = val.toObject();
        QVariantMap m;
        m["rowId"]     = o["rowId"].toInt();
        m["droneName"] = o["droneName"].toString();
        m["operator"]  = o["operator"].toString();
        m["status"]    = o["status"].toString();
        m["battery"]   = o["battery"].toInt();
        rows.append(m);
    }

    emit dataImported(rows);
    QMessageBox::information(nullptr, "Import Successful",
        QString("Imported %1 records.").arg(rows.size()));
}
