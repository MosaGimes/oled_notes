import 'package:flutter/material.dart';

import 'app.dart';
import 'data/repositories/local_storage_service.dart';
import 'data/repositories/notes_repository.dart';
import 'data/services/desktop_window_service.dart';
import 'data/services/export_import_service.dart';
import 'data/services/screenshot_service.dart';
import 'presentation/controllers/notes_controller.dart';
import 'presentation/controllers/settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize offline-first Hive storage (zero cloud dependency)
  final storage = LocalStorageService();
  await storage.init();

  // 2. Wire repositories, services, and state controllers
  final settingsController = SettingsController(storage: storage)..load();
  final notesRepository = NotesRepository(storage);
  final notesController = NotesController(repository: notesRepository)
    ..load(sortOrder: settingsController.settings.sortOrder);

  final screenshotService = ScreenshotService();
  final exportService = ExportImportService();

  // 3. Configure desktop frameless OLED window, tray, and global hotkeys
  await DesktopWindowService.instance.init(
    onNewNote: () {},
    onScreenshot: () {},
    startMinimizedToTray: settingsController.settings.minimizeToTray,
  );

  // 4. Launch app
  runApp(
    OledNotesApp(
      notesController: notesController,
      settingsController: settingsController,
      screenshotService: screenshotService,
      exportService: exportService,
    ),
  );
}
