import 'dart:convert';

import 'package:flutter/material.dart';

import '../../data/models/app_settings.dart';
import '../../data/repositories/local_storage_service.dart';
import '../../data/services/desktop_window_service.dart';
import '../../data/services/security_service.dart';

/// Modular ChangeNotifier managing theme, locale, security, and behavior settings.
class SettingsController extends ChangeNotifier {
  SettingsController({
    required LocalStorageService storage,
    SecurityService? securityService,
  })  : _storage = storage,
        _security = securityService ?? SecurityService();

  static const String _settingsKey = 'app_settings_v1';

  final LocalStorageService _storage;
  final SecurityService _security;

  AppSettings _settings = const AppSettings();
  bool _isLocked = false;

  AppSettings get settings => _settings;
  bool get isLocked => _isLocked;
  Locale get locale => Locale(_settings.languageCode);

  ThemeMode get materialThemeMode {
    switch (_settings.themeMode) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.system:
        return ThemeMode.system;
      case AppThemeMode.amoled:
      case AppThemeMode.dark:
        return ThemeMode.dark;
    }
  }

  void load() {
    final raw = _storage.settingsBox.get(_settingsKey);
    if (raw is String) {
      try {
        _settings =
            AppSettings.fromMap(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        _settings = const AppSettings();
      }
    }
    _isLocked = _settings.appLockEnabled && _settings.pinHash != null;
    DesktopWindowService.instance.minimizeToTray = _settings.minimizeToTray;
    notifyListeners();
  }

  Future<void> update(AppSettings next) async {
    final encryptionChanged =
        next.encryptDatabase != _settings.encryptDatabase;
    _settings = next;
    await _storage.settingsBox.put(
      _settingsKey,
      jsonEncode(_settings.toMap()),
    );
    DesktopWindowService.instance.minimizeToTray = _settings.minimizeToTray;
    if (encryptionChanged) {
      await _storage.setEncryptionEnabled(next.encryptDatabase);
    }
    notifyListeners();
  }

  Future<void> toggleLanguage() {
    final nextCode = _settings.languageCode == 'ar' ? 'en' : 'ar';
    return update(_settings.copyWith(languageCode: nextCode));
  }

  Future<void> setPin(String pin) {
    final hash = _security.hashPin(pin);
    return update(_settings.copyWith(appLockEnabled: true, pinHash: hash));
  }

  Future<void> disableAppLock() {
    return update(
      _settings.copyWith(
        appLockEnabled: false,
        biometricsEnabled: false,
        pinHash: null,
      ),
    );
  }

  bool unlockWithPin(String pin) {
    if (_security.verifyPin(pin, _settings.pinHash)) {
      _isLocked = false;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> unlockWithBiometrics(String reason) async {
    if (!_settings.biometricsEnabled) return false;
    final ok = await _security.authenticateBiometric(reason: reason);
    if (ok) {
      _isLocked = false;
      notifyListeners();
    }
    return ok;
  }

  void lockNow() {
    if (_settings.appLockEnabled && _settings.pinHash != null) {
      _isLocked = true;
      notifyListeners();
    }
  }
}
