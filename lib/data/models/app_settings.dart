enum AppThemeMode { amoled, dark, light, system }

enum UiDensity { compact, normal, comfortable }

enum NoteSortOrder { updatedDesc, createdDesc, titleAsc }

/// Persistent user settings covering appearance, behavior, privacy, and language.
class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.amoled,
    this.accentColorValue = 0xFF00BCD4,
    this.fontFamily = 'System',
    this.fontSize = 15.0,
    this.lineHeight = 1.5,
    this.cornerRadius = 14.0,
    this.uiDensity = UiDensity.normal,
    this.languageCode = 'ar',
    this.highContrast = false,
    this.hotkeyNewNote = 'Ctrl+N',
    this.hotkeyScreenshot = 'Ctrl+Shift+S',
    this.launchOnStartup = false,
    this.minimizeToTray = true,
    this.autosaveSeconds = 2,
    this.sortOrder = NoteSortOrder.updatedDesc,
    this.appLockEnabled = false,
    this.pinHash,
    this.biometricsEnabled = false,
    this.encryptDatabase = false,
    this.incognitoScreenshot = false,
  });

  // Appearance
  final AppThemeMode themeMode;
  final int accentColorValue;
  final String fontFamily;
  final double fontSize;
  final double lineHeight;
  final double cornerRadius;
  final UiDensity uiDensity;

  // Language & Accessibility
  final String languageCode;
  final bool highContrast;

  // Behavior
  final String hotkeyNewNote;
  final String hotkeyScreenshot;
  final bool launchOnStartup;
  final bool minimizeToTray;
  final int autosaveSeconds;
  final NoteSortOrder sortOrder;

  // Privacy & Security
  final bool appLockEnabled;
  final String? pinHash;
  final bool biometricsEnabled;
  final bool encryptDatabase;
  final bool incognitoScreenshot;

  AppSettings copyWith({
    AppThemeMode? themeMode,
    int? accentColorValue,
    String? fontFamily,
    double? fontSize,
    double? lineHeight,
    double? cornerRadius,
    UiDensity? uiDensity,
    String? languageCode,
    bool? highContrast,
    String? hotkeyNewNote,
    String? hotkeyScreenshot,
    bool? launchOnStartup,
    bool? minimizeToTray,
    int? autosaveSeconds,
    NoteSortOrder? sortOrder,
    bool? appLockEnabled,
    Object? pinHash = _sentinel,
    bool? biometricsEnabled,
    bool? encryptDatabase,
    bool? incognitoScreenshot,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      fontFamily: fontFamily ?? this.fontFamily,
      fontSize: fontSize ?? this.fontSize,
      lineHeight: lineHeight ?? this.lineHeight,
      cornerRadius: cornerRadius ?? this.cornerRadius,
      uiDensity: uiDensity ?? this.uiDensity,
      languageCode: languageCode ?? this.languageCode,
      highContrast: highContrast ?? this.highContrast,
      hotkeyNewNote: hotkeyNewNote ?? this.hotkeyNewNote,
      hotkeyScreenshot: hotkeyScreenshot ?? this.hotkeyScreenshot,
      launchOnStartup: launchOnStartup ?? this.launchOnStartup,
      minimizeToTray: minimizeToTray ?? this.minimizeToTray,
      autosaveSeconds: autosaveSeconds ?? this.autosaveSeconds,
      sortOrder: sortOrder ?? this.sortOrder,
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      pinHash: pinHash == _sentinel ? this.pinHash : pinHash as String?,
      biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
      encryptDatabase: encryptDatabase ?? this.encryptDatabase,
      incognitoScreenshot: incognitoScreenshot ?? this.incognitoScreenshot,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'themeMode': themeMode.name,
        'accentColorValue': accentColorValue,
        'fontFamily': fontFamily,
        'fontSize': fontSize,
        'lineHeight': lineHeight,
        'cornerRadius': cornerRadius,
        'uiDensity': uiDensity.name,
        'languageCode': languageCode,
        'highContrast': highContrast,
        'hotkeyNewNote': hotkeyNewNote,
        'hotkeyScreenshot': hotkeyScreenshot,
        'launchOnStartup': launchOnStartup,
        'minimizeToTray': minimizeToTray,
        'autosaveSeconds': autosaveSeconds,
        'sortOrder': sortOrder.name,
        'appLockEnabled': appLockEnabled,
        'pinHash': pinHash,
        'biometricsEnabled': biometricsEnabled,
        'encryptDatabase': encryptDatabase,
        'incognitoScreenshot': incognitoScreenshot,
      };

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      themeMode: AppThemeMode.values.firstWhere(
        (e) => e.name == map['themeMode'],
        orElse: () => AppThemeMode.amoled,
      ),
      accentColorValue: map['accentColorValue'] as int? ?? 0xFF00BCD4,
      fontFamily: map['fontFamily'] as String? ?? 'System',
      fontSize: (map['fontSize'] as num?)?.toDouble() ?? 15.0,
      lineHeight: (map['lineHeight'] as num?)?.toDouble() ?? 1.5,
      cornerRadius: (map['cornerRadius'] as num?)?.toDouble() ?? 14.0,
      uiDensity: UiDensity.values.firstWhere(
        (e) => e.name == map['uiDensity'],
        orElse: () => UiDensity.normal,
      ),
      languageCode: map['languageCode'] as String? ?? 'ar',
      highContrast: map['highContrast'] as bool? ?? false,
      hotkeyNewNote: map['hotkeyNewNote'] as String? ?? 'Ctrl+N',
      hotkeyScreenshot: map['hotkeyScreenshot'] as String? ?? 'Ctrl+Shift+S',
      launchOnStartup: map['launchOnStartup'] as bool? ?? false,
      minimizeToTray: map['minimizeToTray'] as bool? ?? true,
      autosaveSeconds: map['autosaveSeconds'] as int? ?? 2,
      sortOrder: NoteSortOrder.values.firstWhere(
        (e) => e.name == map['sortOrder'],
        orElse: () => NoteSortOrder.updatedDesc,
      ),
      appLockEnabled: map['appLockEnabled'] as bool? ?? false,
      pinHash: map['pinHash'] as String?,
      biometricsEnabled: map['biometricsEnabled'] as bool? ?? false,
      encryptDatabase: map['encryptDatabase'] as bool? ?? false,
      incognitoScreenshot: map['incognitoScreenshot'] as bool? ?? false,
    );
  }
}

const Object _sentinel = Object();
