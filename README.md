# OLED Notes (ملاحظات)

An ultra-lightweight, 100% offline-first note-taking and screen-capture application built with **Flutter (Dart)** using clean architecture, pure OLED black minimalism (`#000000`), and full **Arabic RTL** / **English LTR** support.

## Features

- **Minimalist OLED Dark UI**: Pure `#000000` background, `#2B2B2B` rounded action buttons, subtle thin borders, custom frameless window bar (`Close`, `Minimize`, `More`), and custom vector empty-state illustration (`CustomPainter`).
- **Default Arabic RTL + Seamless English LTR**: Instant language switch without restart.
- **Rich Note Editor**: Markdown editing & live preview, interactive checklists/todo items, tags, color-coding, pinning, folders, and instant full-text search.
- **One-Click Screenshot & Built-In Annotation Editor**: Screen/region capture (desktop via `screen_capturer`, image picker fallback on mobile) with crop, blur/redaction, arrows, highlight pen, text annotations, undo/redo, and direct note attachment.
- **Sticky / Floating Notes Mode**: Always-on-top compact window mode on desktop with live opacity slider.
- **Autosave, Trash & Version History**: Configurable debounced autosave, trash bin with restore/delete forever, and local snapshot history per note.
- **Import / Export**: Export single notes or full vault to **Markdown (.md)**, **PDF (.pdf)**, **HTML (.html)**, and **JSON** backup/restore.
- **Privacy & Security**: Optional App Lock (SHA-256 PIN + Biometrics), encrypted local Hive vault (`HiveAesCipher` + `flutter_secure_storage`), and incognito screenshot mode.
- **Extensive Customization**: AMOLED Black, Dark, Light, and System themes; custom accent color; font family, size, and line height; UI corner radius and density; global hotkeys; system tray & startup toggles; high-contrast mode and keyboard shortcuts.

## Project Structure

```text
oled_notes/
├── pubspec.yaml
├── analysis_options.yaml
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── core/
│   │   ├── constants/app_colors.dart
│   │   ├── localization/app_localizations.dart
│   │   ├── theme/app_theme.dart
│   │   └── utils/debouncer.dart
│   ├── data/
│   │   ├── models/
│   │   │   ├── app_settings.dart
│   │   │   ├── folder.dart
│   │   │   ├── note.dart
│   │   │   └── note_version.dart
│   │   ├── repositories/
│   │   │   ├── local_storage_service.dart
│   │   │   └── notes_repository.dart
│   │   └── services/
│   │       ├── desktop_window_service.dart
│   │       ├── export_import_service.dart
│   │       ├── screenshot_service.dart
│   │       └── security_service.dart
│   └── presentation/
│       ├── controllers/
│       │   ├── notes_controller.dart
│       │   └── settings_controller.dart
│       ├── screens/
│       │   ├── home_screen.dart
│       │   ├── note_editor_screen.dart
│       │   ├── screenshot_editor_screen.dart
│       │   ├── settings_screen.dart
│       │   ├── sticky_note_screen.dart
│       │   ├── trash_screen.dart
│       │   └── version_history_screen.dart
│       └── widgets/
│           ├── custom_window_bar.dart
│           ├── empty_notes_illustration.dart
│           ├── lock_screen.dart
│           ├── note_card.dart
│           └── primary_action_bar.dart
├── android/app/src/main/AndroidManifest.xml
├── ios/Runner/Info.plist
├── linux/CMakeLists.txt
├── macos/Runner/Info.plist
├── windows/CMakeLists.txt
└── test/notes_model_test.dart
```

## Quick Start

```bash
cd oled_notes
flutter pub get
# Run on desktop (Windows / macOS / Linux) or mobile
flutter run -d windows   # or macos / linux / android / ios
# Run unit tests
flutter test
# Build release binary
flutter build windows --release
```

> **Note**: If platform runner folders are missing native scaffolding beyond the included configuration files (`AndroidManifest.xml`, `Info.plist`, `CMakeLists.txt`), run `flutter create . --org com.example` once from the project root and keep the provided `lib/`, `pubspec.yaml`, and platform config overrides.

## Keyboard Shortcuts

| Shortcut | Action |
| :--- | :--- |
| `Ctrl/Cmd + N` | New Note (`+ ملاحظة`) |
| `Ctrl/Cmd + Shift + S` | One-Click Screenshot (`لقطة شاشة`) |
| `Ctrl/Cmd + F` | Focus Search |
| `Ctrl/Cmd + ,` | Open Settings |
| `Ctrl/Cmd + Shift + T` | Open Trash Bin |
