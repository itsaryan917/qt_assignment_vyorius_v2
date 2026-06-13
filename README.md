# Vyorius GCS — Qt/QML Developer Assignment Submission

---

## Quick Start

1. Place `vyorius_logo.png` (provided) inside `resources/`
2. Open `VyoriusGCS.pro` in Qt Creator
3. Build & Run (Qt 5.15 required)

---

## What Was Built

### Task 1 — Custom Logo ✅

The Vyorius eagle logo replaces the default icon in two places:

- **OS taskbar / title bar** — via `app.setWindowIcon()` in `main.cpp`
- **In-app header bar** — via `Image { source: "qrc:/resources/vyorius_logo.png" }` in `main.qml`

A fallback orange "V" circle renders automatically if the PNG is not found (so the app is always presentable).

---

### Task 2 — Map Markers with Delete ✅

**Clicking anywhere on the map:**
- Places a red circle marker at the exact GPS coordinate
- Animates a pulsing ring around each marker (so it's clearly visible on satellite tiles)
- Shows a coordinate toast (Lat / Lng) at the top of the screen that auto-dismisses after 4 seconds
- Labels each marker `WP-1`, `WP-2` etc. (waypoint naming, contextually appropriate for a GCS)

**Clicking a red circle:**
- Opens a themed context menu
- Shows the marker's waypoint name as a non-interactive header
- Has a **Delete** option in red
- Removes the marker from the map instantly

Multiple markers coexist. No limit.

---

### Task 3 — CRUD Table with JSON Import/Export ✅

The table is positioned at the **bottom-right** of the screen as specified. It uses drone fleet data (contextually appropriate for Vyorius).

| Operation | How |
|---|---|
| **Create** | "+ Add Row" button opens a form dialog: Drone Name, Operator, Status, Battery (slider) |
| **Read** | Live `ListView` showing all rows; battery column has a colour-coded progress bar (green/amber/red) |
| **Update** | "✏" button opens a pre-filled Edit dialog; changes apply immediately |
| **Delete** | "🗑" button removes the row instantly |
| **Export** | Saves a pretty-printed JSON array to disk via `QFileDialog` |
| **Import** | Loads a JSON file, validates it, clears the table, and repopulates — with success/error messages |

**Sample exported JSON:**
```json
[
  { "rowId": 1, "droneName": "Vyorius-Alpha", "operator": "Rahul Sharma", "status": "Active", "battery": 87 },
  { "rowId": 2, "droneName": "Vyorius-Beta",  "operator": "Priya Nair",   "status": "Active", "battery": 62 }
]
```

---

## Extra Details (What Makes This Stand Out)

- **Dark GCS theme** — consistent `#0d0f14` background with `#e8622a` Vyorius orange accents; looks like a real ground control station, not a tutorial project
- **Pulsing marker animation** — a ring radiates outward from each marker using `SequentialAnimation`, making waypoints easy to spot on any map tile
- **Battery progress bar** — each drone row shows a colour-coded bar (green > 50%, amber 20–50%, red < 20%) — instantly readable at a glance
- **Status pills** — ONLINE / GPS LOCK / TELEMETRY badges in the header to simulate a real GCS HUD
- **Live clock** — `HH:mm:ss` digital clock in the header bar
- **Row count badge** — the table title shows a live count of rows using a styled orange badge
- **Hover micro-interactions** — all buttons scale and change colour on hover, edit/delete buttons tint blue/red respectively
- **Zoom controls** — `+` / `−` buttons for the map (small detail, shows initiative)
- **Inline C++ bridge** — `TableManager` is cleanly separated (header + implementation), registered as a QML context property, and signals back to QML using `emit dataImported(rows)` — the correct Qt pattern

---

## Architecture

```
main.cpp
  └─ registers TableManager as QML context property
  └─ loads qrc:/qml/main.qml

main.qml
  ├─ ApplicationWindow (dark theme tokens)
  ├─ Header bar (logo, status pills, clock)
  ├─ Map (OSM plugin)
  │   ├─ MouseArea → click to place markers
  │   ├─ Repeater → render red circle + pulse animation per marker
  │   ├─ Menu → Delete option per marker
  │   └─ Coordinate toast (auto-dismiss)
  └─ Table panel (bottom-right)
      ├─ Toolbar (Add, Export, Import buttons)
      ├─ Column headers
      ├─ ListView rows (battery bar, status badge, edit/delete)
      ├─ Add Dialog
      └─ Edit Dialog

TableManager.cpp
  ├─ exportJSON(rows) → QFileDialog save → QJsonDocument → file
  └─ importJSON()     → QFileDialog open → parse → emit dataImported
```

---

## Screen Recording Checklist

- [ ] App title bar shows **Vyorius logo** (not default QGC purple icon)
- [ ] In-app header shows **Vyorius logo** next to "VYORIUS GCS"
- [ ] Click map → **red circle appears** with WP label and pulsing ring
- [ ] **Coordinate toast** shows Lat/Lng at the top, auto-hides
- [ ] Click the red circle → **context menu** opens with Delete option
- [ ] Click Delete → **circle removed**
- [ ] Place **3+ markers** simultaneously, delete them one by one
- [ ] "+ Add Row" → fill form → confirm → **new row appears** in table
- [ ] Edit a row (✏) → change values → confirm → **row updates**
- [ ] Delete a row (🗑) → **row removed immediately**
- [ ] "⬆ Export" → save JSON → **open the file** in a text editor to show the structure
- [ ] "⬇ Import" → load the same file → **table repopulates**

---

*Submitted for Vyorius Qt/QML Developer selection task.*
