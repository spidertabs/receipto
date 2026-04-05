<p align="center">
  <img src="assets/images/icon.png" alt="Receipto Logo" width="120" height="120"/>
</p>

<h1 align="center">🧾 Receipto</h1>
<p align="center">A lightweight, fully offline Flutter app for generating professional PDF receipts.<br/>No server. No internet required. Everything stays on your device.</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-blue?logo=flutter" />
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS-green" />
  <img src="https://img.shields.io/badge/License-MIT-lightgrey" />
  <img src="https://img.shields.io/badge/Network-Offline-orange" />
</p>

---

## 📸 Screenshots

<p align="center">
  <img src="assets/screenshots/home_screen.jpg" alt="Home — Receipt History" width="30%" />
  &nbsp;&nbsp;
  <img src="assets/screenshots/build_receipt_screen.jpg" alt="Build Receipt" width="30%" />
  &nbsp;&nbsp;
  <img src="assets/screenshots/preview_screen.jpg" alt="PDF Preview & Export" width="30%" />
</p>
<p align="center">
  <sub>Home &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; Build Receipt &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; Preview & Export</sub>
</p>

---

## 📦 Project Overview

| Property | Detail |
|---|---|
| Framework | Flutter (Dart) |
| Min SDK | Android 5.0+ / iOS 12+ |
| Storage | Hive (local, NoSQL) |
| PDF Engine | pdf + printing packages |
| State Mgmt | Provider |
| Network | None — fully offline |

---

## ✨ Features

| Feature | Description |
|---|---|
| 🔁 Mode Toggle | Switch between Personal and Business receipt |
| ➕ Smart Item Entry | Add items with name, qty, price — totals auto-calculated |
| 👁️ Live Preview | See exactly how the PDF will look before downloading |
| 📥 PDF Export | Download, share (WhatsApp/Email), or print |
| 🗂️ Receipt History | All receipts saved locally via Hive |
| 🏪 Business Fields | Logo, Company Name, TIN, Tax Rate |
| 🔒 Fully Offline | Zero internet. Zero server. Data stays on device |

---

## 🏗️ Build Plan

### Stage 1 — Project Scaffold & Models
- [x] `pubspec.yaml` with all dependencies
- [x] `ReceiptItem` model (name, qty, price)
- [x] `Receipt` model (mode, items, business info, timestamps)
- [x] Hive adapter generation setup

### Stage 2 — State & Services
- [x] `ReceiptProvider` — manages live receipt state, item CRUD, totals
- [x] `StorageService` — Hive open/save/load/delete receipts
- [x] `PdfService` — builds and returns PDF bytes

### Stage 3 — Screens
- [x] `HomeScreen` — receipt history list + FAB to create new
- [x] `BuildReceiptScreen` — mode toggle, business fields, item entry
- [x] `PreviewScreen` — live receipt preview before PDF export

### Stage 4 — Widgets
- [x] `ItemRow` — editable item row with auto-calc
- [x] `ReceiptCard` — history card (date, total, mode)
- [x] `ModeBanner` — Personal / Business toggle chip

### Stage 5 — PDF Generation
- [x] Personal layout: name, date, items table, total
- [x] Business layout: logo placeholder, company name, TIN, items table, tax, total
- [x] Download to device
- [x] Share via system share sheet (WhatsApp, Email, etc.)

---

## 📁 Folder Structure

```
lib/
├── main.dart
├── models/
│   ├── receipt.dart               # Receipt + ReceiptItem data classes
│   └── receipt.g.dart             # Hive generated adapter (run build_runner)
├── providers/
│   └── receipt_provider.dart      # ChangeNotifier state
├── screens/
│   ├── home_screen.dart           # History list
│   ├── build_receipt_screen.dart  # Create/edit receipt
│   └── preview_screen.dart        # Live preview + export
├── services/
│   ├── storage_service.dart       # Hive read/write
│   └── pdf_service.dart           # PDF generation logic
└── widgets/
    ├── item_row.dart
    ├── receipt_card.dart
    └── mode_banner.dart
assets/
├── fonts/                         # Optional custom fonts
├── images/
│   └── logo.png                   # App logo (also used in Business PDF header)
└── screenshots/
    ├── home_screen.png
    ├── build_receipt_screen.png
    └── preview_screen.png
```

---

## 🚀 Getting Started

### 1. Install Flutter
https://docs.flutter.dev/get-started/install

### 2. Get dependencies
```bash
flutter pub get
```

### 3. Generate Hive adapters
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 4. Run the app
```bash
flutter run
```

---

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.2          # State management
  hive: ^2.2.3              # Local storage
  hive_flutter: ^1.1.0      # Hive + Flutter init
  pdf: ^3.10.8              # PDF document builder
  printing: ^5.12.0         # PDF preview + share + print
  path_provider: ^2.1.3     # Device paths
  uuid: ^4.3.3              # Unique receipt IDs
  intl: ^0.19.0             # Date/currency formatting
  image_picker: ^1.0.7      # Business logo upload
  share_plus: ^7.2.2        # Share via WhatsApp/Email

dev_dependencies:
  hive_generator: ^2.0.1
  build_runner: ^2.4.8
```

---

## 🔧 Notes

- Run `build_runner` every time you change Hive model annotations
- Logo image is stored as a file path string; picked via `image_picker`
- PDF bytes are generated in memory — no temp files needed for sharing
- Hive box name: `'receipts'`
- Place screenshot images in `assets/screenshots/` to populate the README preview above

---

## 📄 License
MIT — free to use, modify, and distribute.