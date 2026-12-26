import 'package:hive_flutter/hive_flutter.dart';

import '../services/security_service.dart';

/// Manages ultra-lightweight local Hive boxes (100% offline, zero cloud dependency).
class LocalStorageService {
  LocalStorageService({SecurityService? securityService})
      : _securityService = securityService ?? SecurityService();

  static const String settingsBoxName = 'settings_box';
  static const String notesBoxName = 'notes_box';
  static const String foldersBoxName = 'folders_box';
  static const String historyBoxName = 'history_box';

  final SecurityService _securityService;

  late Box<dynamic> settingsBox;
  late Box<dynamic> notesBox;
  late Box<dynamic> foldersBox;
  late Box<dynamic> historyBox;

  Future<void> init() async {
    await Hive.initFlutter();
    settingsBox = await Hive.openBox<dynamic>(settingsBoxName);

    final encrypted =
        settingsBox.get('encryptDatabaseFlag', defaultValue: false) == true;
    await _openDataBoxes(encrypted: encrypted);
  }

  Future<void> _openDataBoxes({required bool encrypted}) async {
    HiveCipher? cipher;
    if (encrypted) {
      cipher = await _securityService.getOrCreateHiveCipher();
    }
    notesBox = await Hive.openBox<dynamic>(
      notesBoxName,
      encryptionCipher: cipher,
    );
    foldersBox = await Hive.openBox<dynamic>(
      foldersBoxName,
      encryptionCipher: cipher,
    );
    historyBox = await Hive.openBox<dynamic>(
      historyBoxName,
      encryptionCipher: cipher,
    );
  }

  /// Migrates existing data cleanly when toggling AES-256 local encryption.
  Future<void> setEncryptionEnabled(bool enabled) async {
    final notesSnapshot = Map<dynamic, dynamic>.from(notesBox.toMap());
    final foldersSnapshot = Map<dynamic, dynamic>.from(foldersBox.toMap());
    final historySnapshot = Map<dynamic, dynamic>.from(historyBox.toMap());

    await notesBox.close();
    await foldersBox.close();
    await historyBox.close();

    await Hive.deleteBoxFromDisk(notesBoxName);
    await Hive.deleteBoxFromDisk(foldersBoxName);
    await Hive.deleteBoxFromDisk(historyBoxName);

    await settingsBox.put('encryptDatabaseFlag', enabled);
    await _openDataBoxes(encrypted: enabled);

    await notesBox.putAll(notesSnapshot);
    await foldersBox.putAll(foldersSnapshot);
    await historyBox.putAll(historySnapshot);
  }
}
