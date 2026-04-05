# ⚡ Quick Setup Guide — Receipto

## Prerequisites
- Flutter SDK ≥ 3.0.0 installed → https://docs.flutter.dev/get-started/install
- Android Studio or VS Code with Flutter extension
- A connected device or emulator

---

## Steps

### 1. Extract the zip
```
unzip receipt_gen.zip
cd receipt_app
```

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Generate Hive adapters
> ⚠️ This step is required before first run.
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```
This regenerates `lib/models/receipt.g.dart` from the Hive annotations.

### 4. Run the app
```bash
flutter run
```

---

## Folder Quick Reference

| File | Purpose |
|---|---|
| `lib/main.dart` | App entry point, theme, Provider setup |
| `lib/models/receipt.dart` | Data models (Receipt, ReceiptItem, ReceiptMode) |
| `lib/models/receipt.g.dart` | Auto-generated Hive adapters — do not edit manually |
| `lib/providers/receipt_provider.dart` | All state: draft receipt, history, CRUD |
| `lib/services/storage_service.dart` | Hive open/save/load/delete |
| `lib/services/pdf_service.dart` | PDF builder + share/print |
| `lib/screens/home_screen.dart` | Receipt history list |
| `lib/screens/build_receipt_screen.dart` | Receipt builder form |
| `lib/screens/preview_screen.dart` | Live preview + export |
| `lib/widgets/item_row.dart` | Editable item row with auto-total |
| `lib/widgets/receipt_card.dart` | History list card |
| `lib/widgets/mode_banner.dart` | Personal/Business toggle |

---

## Customising Currency

Default currency is `UGX`. The dropdown in the builder screen supports:
`UGX`, `USD`, `KES`, `TZS`, `EUR`, `GBP`

To add more, edit the `DropdownButton` in `build_receipt_screen.dart`.

## Customising Tax Label

Edit `pdf_service.dart` → `_buildTotals()` to change the tax label format.

## Changing App Colours

Edit `main.dart` → `seedColor` in `ThemeData`:
```dart
colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
```

---

## Common Issues

| Problem | Fix |
|---|---|
| `receipt.g.dart` errors | Run `flutter pub run build_runner build --delete-conflicting-outputs` |
| Logo not showing in PDF | Make sure the file path from `image_picker` is still valid at PDF generation time |
| Share sheet not appearing | Test on a physical device; emulators may not have share targets |
| Hive box not found | Make sure `StorageService.init()` is awaited before `runApp()` in `main.dart` |
