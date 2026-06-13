import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtLocation 5.15
import QtPositioning 5.15

ApplicationWindow {
    id: root
    visible: true
    width: 1400
    height: 860
    title: "Vyorius Ground Control Station"
    minimumWidth: 900
    minimumHeight: 600

    // ─── THEME TOKENS ────────────────────────────────────────────────────────
    readonly property color clrBg:        "#0d0f14"
    readonly property color clrPanel:     "#151820"
    readonly property color clrBorder:    "#252a35"
    readonly property color clrAccent:    "#e8622a"       // Vyorius orange
    readonly property color clrAccentDim: "#7a3114"
    readonly property color clrText:      "#e2e6ef"
    readonly property color clrMuted:     "#6b7280"
    readonly property color clrGreen:     "#22c55e"
    readonly property color clrRed:       "#ef4444"
    readonly property color clrBlue:      "#3b82f6"

    // ─── MARKER STORE ────────────────────────────────────────────────────────
    ListModel { id: markerModel }
    property int nextMarkerId: 1

    // ─── TABLE STORE ─────────────────────────────────────────────────────────
    ListModel {
        id: tableModel
        ListElement { rowId: 1; droneName: "Vyorius-Alpha"; operator: "Rahul Sharma";   status: "Active";   battery: 87 }
        ListElement { rowId: 2; droneName: "Vyorius-Beta";  operator: "Priya Nair";     status: "Active";   battery: 62 }
        ListElement { rowId: 3; droneName: "Vyorius-Gamma"; operator: "Amir Khan";      status: "Inactive"; battery: 15 }
        ListElement { rowId: 4; droneName: "Vyorius-Delta"; operator: "Sara Thomas";    status: "Active";   battery: 94 }
        ListElement { rowId: 5; droneName: "Vyorius-Omega"; operator: "Dev Patel";      status: "Inactive"; battery: 38 }
    }
    property int nextRowId: 6

    // ─── MAP PLUGIN ──────────────────────────────────────────────────────────
    Plugin {
        id: mapPlugin
        name: "osm"
    }

    // ─── ROOT BACKGROUND ─────────────────────────────────────────────────────
    color: clrBg

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // ════════════════════════════════════════════════════════════════════
        // TOP BAR
        // ════════════════════════════════════════════════════════════════════
        Rectangle {
            Layout.fillWidth: true
            height: 52
            color: clrPanel
            Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: clrBorder }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                spacing: 12

                // ── TASK 1: Custom logo ──────────────────────────────────
                Image {
                    source: "qrc:/resources/vyorius_logo.png"
                    height: 34; width: 34
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    // Fallback: draw orange circle if image missing
                    Rectangle {
                        anchors.fill: parent
                        visible: parent.status === Image.Error
                        color: root.clrAccent
                        radius: width / 2
                        Text { anchors.centerIn: parent; text: "V"; color: "white"; font.bold: true; font.pixelSize: 18 }
                    }
                }

                Text {
                    text: "VYORIUS  GCS"
                    color: root.clrText
                    font.pixelSize: 15
                    font.bold: true
                    font.letterSpacing: 2
                }

                Rectangle { width: 1; height: 28; color: root.clrBorder }

                // ── Live status pills ─────────────────────────────────────
                Repeater {
                    model: [
                        { label: "ONLINE",  color: root.clrGreen },
                        { label: "GPS LOCK", color: root.clrGreen },
                        { label: "TELEMETRY", color: root.clrBlue }
                    ]
                    delegate: Rectangle {
                        height: 22; radius: 11
                        width: pillText.implicitWidth + 16
                        color: modelData.color + "22"
                        border.color: modelData.color + "55"
                        Text {
                            id: pillText
                            anchors.centerIn: parent
                            text: modelData.label
                            color: modelData.color
                            font.pixelSize: 10
                            font.bold: true
                            font.letterSpacing: 1
                        }
                    }
                }

                Item { Layout.fillWidth: true }

                // ── Marker counter ────────────────────────────────────────
                RowLayout {
                    spacing: 6
                    Text { text: "📍"; font.pixelSize: 13 }
                    Text {
                        text: markerModel.count + " marker" + (markerModel.count !== 1 ? "s" : "")
                        color: root.clrMuted
                        font.pixelSize: 13
                    }
                }

                Rectangle { width: 1; height: 28; color: root.clrBorder }

                // ── Clock ─────────────────────────────────────────────────
                Text {
                    id: clockLabel
                    color: root.clrMuted
                    font.pixelSize: 13
                    font.family: "monospace"
                    Timer {
                        running: true; repeat: true; interval: 1000
                        onTriggered: clockLabel.text = Qt.formatDateTime(new Date(), "dd MMM yyyy   HH:mm:ss")
                        Component.onCompleted: triggered()
                    }
                }
            }
        }

        // ════════════════════════════════════════════════════════════════════
        // MAIN CONTENT
        // ════════════════════════════════════════════════════════════════════
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            // ── MAP ───────────────────────────────────────────────────────
            Map {
                id: mapView
                anchors.fill: parent
                plugin: mapPlugin
                center: QtPositioning.coordinate(28.6139, 77.2090)
                zoomLevel: 13
                copyrightsVisible: false

                // ── TASK 2: Click → red circle marker ─────────────────
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: function(mouse) {
                        if (mouse.button !== Qt.LeftButton) return
                        var coord = mapView.toCoordinate(Qt.point(mouse.x, mouse.y))
                        var id = root.nextMarkerId++
                        markerModel.append({
                            markerId: id,
                            lat:      coord.latitude,
                            lng:      coord.longitude,
                            label:    "WP-" + id
                        })
                        // Show coordinate toast
                        coordToast.latText = coord.latitude.toFixed(6)
                        coordToast.lngText = coord.longitude.toFixed(6)
                        coordToast.visible = true
                        coordToast.opacity = 1
                        toastHideTimer.restart()
                    }
                }

                // Render markers
                Repeater {
                    model: markerModel
                    delegate: MapQuickItem {
                        id: markerItem
                        coordinate: QtPositioning.coordinate(model.lat, model.lng)
                        anchorPoint.x: markerRoot.width  / 2
                        anchorPoint.y: markerRoot.height / 2

                        sourceItem: Item {
                            id: markerRoot
                            width: 60; height: 48

                            // Outer pulsing ring
                            Rectangle {
                                id: pulseRing
                                anchors.centerIn: markerDot
                                width: 28; height: 28; radius: 14
                                color: "transparent"
                                border.color: root.clrRed
                                border.width: 1.5
                                opacity: 0.5
                                SequentialAnimation on scale {
                                    loops: Animation.Infinite
                                    NumberAnimation { to: 1.8; duration: 800; easing.type: Easing.OutQuad }
                                    NumberAnimation { to: 1.0; duration: 200 }
                                }
                                SequentialAnimation on opacity {
                                    loops: Animation.Infinite
                                    NumberAnimation { to: 0; duration: 800 }
                                    NumberAnimation { to: 0.5; duration: 200 }
                                }
                            }

                            // Red circle (Task 2)
                            Rectangle {
                                id: markerDot
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.top: parent.top
                                width: 18; height: 18; radius: 9
                                color: root.clrRed
                                border.color: "white"
                                border.width: 2
                                scale: markerMouseArea.containsMouse ? 1.2 : 1.0
                                Behavior on scale { NumberAnimation { duration: 120 } }

                                MouseArea {
                                    id: markerMouseArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    // Task 2: click marker → popup with Delete
                                    onClicked: {
                                        deleteMenu.currentIndex = index
                                        deleteMenu.currentLabel = model.label
                                        deleteMenu.popup()
                                    }
                                }
                            }

                            // Waypoint label
                            Rectangle {
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.bottom: parent.bottom
                                height: 16; radius: 3
                                width: wpLabel.implicitWidth + 8
                                color: "#cc000000"
                                Text {
                                    id: wpLabel
                                    anchors.centerIn: parent
                                    text: model.label
                                    color: "white"
                                    font.pixelSize: 9
                                    font.bold: true
                                }
                            }
                        }
                    }
                }
            }

            // ── Coordinate toast ──────────────────────────────────────────
            Rectangle {
                id: coordToast
                visible: false
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.topMargin: 16
                color: "#e0000000"
                radius: 8
                width: toastRow.implicitWidth + 24
                height: 40

                property string latText: ""
                property string lngText: ""

                Behavior on opacity { NumberAnimation { duration: 200 } }

                Row {
                    id: toastRow
                    anchors.centerIn: parent
                    spacing: 16
                    Text { text: "LAT"; color: root.clrMuted; font.pixelSize: 10; font.bold: true; anchors.verticalCenter: parent.verticalCenter }
                    Text { text: coordToast.latText; color: "white"; font.pixelSize: 13; font.family: "monospace"; anchors.verticalCenter: parent.verticalCenter }
                    Rectangle { width: 1; height: 20; color: root.clrBorder; anchors.verticalCenter: parent.verticalCenter }
                    Text { text: "LNG"; color: root.clrMuted; font.pixelSize: 10; font.bold: true; anchors.verticalCenter: parent.verticalCenter }
                    Text { text: coordToast.lngText; color: "white"; font.pixelSize: 13; font.family: "monospace"; anchors.verticalCenter: parent.verticalCenter }
                }

                Timer {
                    id: toastHideTimer
                    interval: 4000
                    onTriggered: {
                        coordToast.opacity = 0
                        hideDelay.start()
                    }
                }
                Timer {
                    id: hideDelay
                    interval: 220
                    onTriggered: coordToast.visible = false
                }
            }

            // ── Marker context menu (Task 2: Delete) ──────────────────────
            Menu {
                id: deleteMenu
                property int currentIndex: -1
                property string currentLabel: ""
                background: Rectangle {
                    color: root.clrPanel
                    border.color: root.clrBorder
                    radius: 8
                }
                MenuItem {
                    text: "📍  " + deleteMenu.currentLabel
                    enabled: false
                    contentItem: Text {
                        text: parent.text
                        color: root.clrMuted
                        font.pixelSize: 12
                        font.bold: true
                        leftPadding: 12
                    }
                    background: Item {}
                }
                MenuSeparator { contentItem: Rectangle { height: 1; color: root.clrBorder } }
                MenuItem {
                    text: "  Delete marker"
                    contentItem: Text {
                        text: parent.text
                        color: root.clrRed
                        font.pixelSize: 13
                        leftPadding: 12
                    }
                    background: Rectangle {
                        color: parent.highlighted ? root.clrRed + "22" : "transparent"
                        radius: 4
                    }
                    onTriggered: {
                        if (deleteMenu.currentIndex >= 0)
                            markerModel.remove(deleteMenu.currentIndex)
                    }
                }
            }

            // ════════════════════════════════════════════════════════════════
            // TASK 3: CRUD TABLE (bottom-right)
            // ════════════════════════════════════════════════════════════════
            Rectangle {
                id: tablePanel
                anchors.right:  parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 16
                width: 540
                height: 360
                color: root.clrPanel
                radius: 12
                border.color: root.clrBorder
                clip: true

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 0
                    spacing: 0

                    // ── Table toolbar ─────────────────────────────────────
                    Rectangle {
                        Layout.fillWidth: true
                        height: 48
                        color: "transparent"
                        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: root.clrBorder }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 10
                            spacing: 8

                            Text {
                                text: "Drone Fleet"
                                color: root.clrText
                                font.pixelSize: 13
                                font.bold: true
                            }
                            Rectangle {
                                width: rowCountBadge.implicitWidth + 10
                                height: 18; radius: 9
                                color: root.clrAccent + "33"
                                border.color: root.clrAccent + "66"
                                Text {
                                    id: rowCountBadge
                                    anchors.centerIn: parent
                                    text: tableModel.count
                                    color: root.clrAccent
                                    font.pixelSize: 10
                                    font.bold: true
                                }
                            }

                            Item { Layout.fillWidth: true }

                            // Add
                            Rectangle {
                                height: 30; radius: 6
                                width: addBtnText.implicitWidth + 20
                                color: root.clrAccent
                                Text { id: addBtnText; anchors.centerIn: parent; text: "+ Add Row"; color: "white"; font.pixelSize: 12; font.bold: true }
                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: addDialog.open() }
                                scale: addBtnMa.containsMouse ? 0.96 : 1.0
                                Behavior on scale { NumberAnimation { duration: 100 } }
                                MouseArea { id: addBtnMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: addDialog.open() }
                            }
                            // Export
                            Rectangle {
                                height: 30; radius: 6; width: 76
                                color: "transparent"; border.color: root.clrBorder
                                Text { anchors.centerIn: parent; text: "⬆ Export"; color: root.clrText; font.pixelSize: 12 }
                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: tableManager.exportJSON(buildExportList()) }
                            }
                            // Import
                            Rectangle {
                                height: 30; radius: 6; width: 76
                                color: "transparent"; border.color: root.clrBorder
                                Text { anchors.centerIn: parent; text: "⬇ Import"; color: root.clrText; font.pixelSize: 12 }
                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: tableManager.importJSON() }
                            }
                        }
                    }

                    // ── Column headers ────────────────────────────────────
                    Rectangle {
                        Layout.fillWidth: true
                        height: 32
                        color: "#0a0c10"
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 10
                            spacing: 0
                            Repeater {
                                model: ["ID", "Drone Name", "Operator", "Battery", "Status", "Actions"]
                                Text {
                                    text: modelData
                                    color: root.clrMuted
                                    font.pixelSize: 10
                                    font.bold: true
                                    font.letterSpacing: 1
                                    Layout.fillWidth: true
                                }
                            }
                        }
                    }

                    // ── Rows ──────────────────────────────────────────────
                    ListView {
                        id: tableView
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        model: tableModel
                        clip: true
                        ScrollBar.vertical: ScrollBar {
                            policy: ScrollBar.AsNeeded
                            contentItem: Rectangle { radius: 2; color: root.clrBorder }
                        }

                        delegate: Rectangle {
                            width: tableView.width
                            height: 42
                            color: index % 2 === 0 ? "transparent" : "#ffffff08"
                            Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: root.clrBorder; opacity: 0.4 }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 14
                                anchors.rightMargin: 10
                                spacing: 0

                                Text { text: "#" + model.rowId; color: root.clrMuted; font.pixelSize: 11; Layout.fillWidth: true }
                                Text { text: model.droneName;   color: root.clrText;  font.pixelSize: 12; font.bold: true; Layout.fillWidth: true; elide: Text.ElideRight }
                                Text { text: model.operator;    color: root.clrText;  font.pixelSize: 11; Layout.fillWidth: true; elide: Text.ElideRight }

                                // Battery bar
                                Item {
                                    Layout.fillWidth: true
                                    height: 42
                                    RowLayout {
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: 6
                                        Rectangle {
                                            width: 44; height: 8; radius: 4
                                            color: root.clrBorder
                                            Rectangle {
                                                width: parent.width * (model.battery / 100)
                                                height: parent.height; radius: parent.radius
                                                color: model.battery > 50 ? root.clrGreen
                                                     : model.battery > 20 ? "#f59e0b"
                                                     : root.clrRed
                                            }
                                        }
                                        Text {
                                            text: model.battery + "%"
                                            color: model.battery > 50 ? root.clrGreen
                                                 : model.battery > 20 ? "#f59e0b"
                                                 : root.clrRed
                                            font.pixelSize: 10
                                        }
                                    }
                                }

                                // Status badge
                                Rectangle {
                                    Layout.fillWidth: true
                                    height: 20; radius: 10
                                    width: statusText.implicitWidth + 14
                                    color: model.status === "Active" ? root.clrGreen + "22" : root.clrRed + "22"
                                    border.color: model.status === "Active" ? root.clrGreen + "66" : root.clrRed + "66"
                                    Text {
                                        id: statusText
                                        anchors.centerIn: parent
                                        text: model.status
                                        color: model.status === "Active" ? root.clrGreen : root.clrRed
                                        font.pixelSize: 10
                                        font.bold: true
                                    }
                                }

                                // Action buttons
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 6
                                    Rectangle {
                                        width: 28; height: 28; radius: 6
                                        color: editMa.containsMouse ? root.clrBlue + "33" : "transparent"
                                        border.color: root.clrBorder
                                        Text { anchors.centerIn: parent; text: "✏"; font.pixelSize: 12 }
                                        MouseArea {
                                            id: editMa
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                editDialog.editIdx        = index
                                                editDialog.nameVal        = model.droneName
                                                editDialog.operatorVal    = model.operator
                                                editDialog.batteryVal     = model.battery
                                                editDialog.statusVal      = model.status
                                                editDialog.open()
                                            }
                                        }
                                    }
                                    Rectangle {
                                        width: 28; height: 28; radius: 6
                                        color: delMa.containsMouse ? root.clrRed + "33" : "transparent"
                                        border.color: root.clrBorder
                                        Text { anchors.centerIn: parent; text: "🗑"; font.pixelSize: 12 }
                                        MouseArea {
                                            id: delMa
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: tableModel.remove(index)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // ── Map zoom controls ─────────────────────────────────────────
            Column {
                anchors.right: tablePanel.left
                anchors.bottom: parent.bottom
                anchors.margins: 16
                spacing: 4
                Repeater {
                    model: ["+", "−"]
                    Rectangle {
                        width: 36; height: 36; radius: 8
                        color: root.clrPanel; border.color: root.clrBorder
                        Text { anchors.centerIn: parent; text: modelData; color: root.clrText; font.pixelSize: 18 }
                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onClicked: mapView.zoomLevel += (modelData === "+" ? 1 : -1)
                        }
                    }
                }
            }
        }
    }

    // ════════════════════════════════════════════════════════════════════════
    // ADD DIALOG
    // ════════════════════════════════════════════════════════════════════════
    Dialog {
        id: addDialog
        title: "Add Drone"
        anchors.centerIn: parent
        width: 360
        modal: true
        standardButtons: Dialog.Ok | Dialog.Cancel
        background: Rectangle { color: root.clrPanel; border.color: root.clrBorder; radius: 12 }
        header: Rectangle {
            color: "transparent"; height: 52
            Text { anchors.left: parent.left; anchors.leftMargin: 20; anchors.verticalCenter: parent.verticalCenter
                   text: "Add Drone"; color: root.clrText; font.pixelSize: 15; font.bold: true }
        }
        onAccepted: {
            if (addDroneNameField.text.trim() === "") return
            tableModel.append({
                rowId:     root.nextRowId++,
                droneName: addDroneNameField.text.trim(),
                operator:  addOperatorField.text.trim() || "Unassigned",
                status:    addStatusCombo.currentText,
                battery:   addBatterySlider.value
            })
            addDroneNameField.clear(); addOperatorField.clear()
            addBatterySlider.value = 100
        }
        ColumnLayout {
            width: parent.width - 40; x: 20; spacing: 12
            DialogField { label: "Drone Name *"; control: TextField { id: addDroneNameField; Layout.fillWidth: true; placeholderText: "e.g. Vyorius-Epsilon"; background: Rectangle { color: root.clrBg; radius: 6; border.color: root.clrBorder } color: root.clrText } }
            DialogField { label: "Operator";    control: TextField { id: addOperatorField;   Layout.fillWidth: true; placeholderText: "Full name"; background: Rectangle { color: root.clrBg; radius: 6; border.color: root.clrBorder } color: root.clrText } }
            DialogField { label: "Status";      control: ComboBox  { id: addStatusCombo;     Layout.fillWidth: true; model: ["Active", "Inactive"]; background: Rectangle { color: root.clrBg; radius: 6; border.color: root.clrBorder } contentItem: Text { text: addStatusCombo.currentText; color: root.clrText; leftPadding: 10; verticalAlignment: Text.AlignVCenter } } }
            ColumnLayout {
                Layout.fillWidth: true; spacing: 4
                Text { text: "Battery: " + addBatterySlider.value + "%"; color: root.clrMuted; font.pixelSize: 12 }
                Slider { id: addBatterySlider; Layout.fillWidth: true; from: 0; to: 100; value: 100; stepSize: 1 }
            }
        }
    }

    // ════════════════════════════════════════════════════════════════════════
    // EDIT DIALOG
    // ════════════════════════════════════════════════════════════════════════
    Dialog {
        id: editDialog
        title: "Edit Drone"
        anchors.centerIn: parent
        width: 360
        modal: true
        standardButtons: Dialog.Ok | Dialog.Cancel
        background: Rectangle { color: root.clrPanel; border.color: root.clrBorder; radius: 12 }
        header: Rectangle {
            color: "transparent"; height: 52
            Text { anchors.left: parent.left; anchors.leftMargin: 20; anchors.verticalCenter: parent.verticalCenter
                   text: "Edit Drone"; color: root.clrText; font.pixelSize: 15; font.bold: true }
        }

        property int    editIdx:     -1
        property string nameVal:     ""
        property string operatorVal: ""
        property int    batteryVal:  100
        property string statusVal:   "Active"

        onNameValChanged:     editDroneNameField.text  = nameVal
        onOperatorValChanged: editOperatorField.text   = operatorVal
        onBatteryValChanged:  editBatterySlider.value  = batteryVal
        onStatusValChanged:   editStatusCombo.currentIndex = (statusVal === "Active" ? 0 : 1)

        onAccepted: {
            if (editIdx >= 0) {
                tableModel.set(editIdx, {
                    rowId:     tableModel.get(editIdx).rowId,
                    droneName: editDroneNameField.text.trim(),
                    operator:  editOperatorField.text.trim(),
                    status:    editStatusCombo.currentText,
                    battery:   editBatterySlider.value
                })
            }
        }
        ColumnLayout {
            width: parent.width - 40; x: 20; spacing: 12
            DialogField { label: "Drone Name *"; control: TextField { id: editDroneNameField; Layout.fillWidth: true; background: Rectangle { color: root.clrBg; radius: 6; border.color: root.clrBorder } color: root.clrText } }
            DialogField { label: "Operator";    control: TextField { id: editOperatorField;   Layout.fillWidth: true; background: Rectangle { color: root.clrBg; radius: 6; border.color: root.clrBorder } color: root.clrText } }
            DialogField { label: "Status";      control: ComboBox  { id: editStatusCombo;     Layout.fillWidth: true; model: ["Active", "Inactive"]; background: Rectangle { color: root.clrBg; radius: 6; border.color: root.clrBorder } contentItem: Text { text: editStatusCombo.currentText; color: root.clrText; leftPadding: 10; verticalAlignment: Text.AlignVCenter } } }
            ColumnLayout {
                Layout.fillWidth: true; spacing: 4
                Text { text: "Battery: " + editBatterySlider.value + "%"; color: root.clrMuted; font.pixelSize: 12 }
                Slider { id: editBatterySlider; Layout.fillWidth: true; from: 0; to: 100; stepSize: 1 }
            }
        }
    }

    // ─── JSON export helper ───────────────────────────────────────────────
    function buildExportList() {
        var arr = []
        for (var i = 0; i < tableModel.count; i++) {
            var r = tableModel.get(i)
            arr.push({ rowId: r.rowId, droneName: r.droneName, operator: r.operator, status: r.status, battery: r.battery })
        }
        return arr
    }

    // ─── Import signal handler ────────────────────────────────────────────
    Connections {
        target: tableManager
        function onDataImported(rows) {
            tableModel.clear()
            for (var i = 0; i < rows.length; i++) tableModel.append(rows[i])
        }
    }
}

// ── Reusable field row component (inline) ───────────────────────────────────
component DialogField: ColumnLayout {
    property string label: ""
    property alias control: ctrlLoader.children
    Layout.fillWidth: true
    spacing: 4
    Text { text: label; color: "#6b7280"; font.pixelSize: 11 }
    Item { id: ctrlLoader; Layout.fillWidth: true; implicitHeight: children.length ? children[0].implicitHeight : 0 }
}
