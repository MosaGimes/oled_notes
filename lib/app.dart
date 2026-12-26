import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/localization/app_localizations.dart';
import 'core/theme/app_theme.dart';
import 'data/models/app_settings.dart';
import 'data/services/export_import_service.dart';
import 'data/services/screenshot_service.dart';
import 'presentation/controllers/notes_controller.dart';
import 'presentation/controllers/settings_controller.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/widgets/lock_screen.dart';

/// Root MaterialApp wired with reactive theme, Arabic RTL default, and App Lock.
class OledNotesApp extends StatelessWidget {
  const OledNotesApp({
    super.key,
    required this.notesController,
    required this.settingsController,
    required this.screenshotService,
    required this.exportService,
  });

  final NotesController notesController;
  final SettingsController settingsController;
  final ScreenshotService screenshotService;
  final ExportImportService exportService;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settingsController,
      builder: (context, _) {
        final s = settingsController.settings;
        final isAmoled = s.themeMode == AppThemeMode.amoled ||
            s.themeMode == AppThemeMode.system;

        return MaterialApp(
          title: 'Notes',
          debugShowCheckedModeBanner: false,
          locale: settingsController.locale,
          supportedLocales: const <Locale>[
            Locale('ar'),
            Locale('en'),
          ],
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          themeMode: settingsController.materialThemeMode,
          theme: AppTheme.buildLight(s),
          darkTheme: AppTheme.buildDark(s, amoled: isAmoled),
          home: settingsController.isLocked
              ? LockScreen(settingsController: settingsController)
              : HomeScreen(
                  notesController: notesController,
                  settingsController: settingsController,
                  screenshotService: screenshotService,
                  exportService: exportService,
                ),
        );
      },
    );
  }
}
