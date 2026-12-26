import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localizations.dart';
import '../../data/models/app_settings.dart';
import '../controllers/settings_controller.dart';

/// Extensive Settings screen covering Appearance, Behavior, Privacy/Security,
/// and Language/Accessibility options.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.settingsController});

  final SettingsController settingsController;

  static const List<String> _fontChoices = <String>[
    'System',
    'Roboto',
    'Cairo',
    'Tajawal',
    'IBM Plex Sans Arabic',
    'monospace',
  ];

  Future<void> _showPinDialog(
    BuildContext context,
    SettingsController controller,
  ) async {
    final l10n = AppLocalizations.of(context);
    final pinCtrl = TextEditingController();
    final pin = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.tr('set_pin')),
        content: TextField(
          controller: pinCtrl,
          obscureText: true,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(hintText: '1234'),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(pinCtrl.text.trim()),
            child: Text(l10n.tr('save')),
          ),
        ],
      ),
    );
    if (pin != null && pin.length >= 4) {
      await controller.setPin(pin);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tr('settings'))),
      body: ListenableBuilder(
        listenable: settingsController,
        builder: (context, _) {
          final s = settingsController.settings;
          return ListView(
            padding: const EdgeInsets.all(14),
            children: <Widget>[
              _SectionHeader(l10n.tr('sec_appearance')),
              Card(
                child: Column(
                  children: <Widget>[
                    ListTile(
                      title: Text(l10n.tr('theme_mode')),
                      trailing: DropdownButton<AppThemeMode>(
                        value: s.themeMode,
                        underline: const SizedBox.shrink(),
                        items: <DropdownMenuItem<AppThemeMode>>[
                          DropdownMenuItem(
                            value: AppThemeMode.amoled,
                            child: Text(l10n.tr('theme_amoled')),
                          ),
                          DropdownMenuItem(
                            value: AppThemeMode.dark,
                            child: Text(l10n.tr('theme_dark')),
                          ),
                          DropdownMenuItem(
                            value: AppThemeMode.light,
                            child: Text(l10n.tr('theme_light')),
                          ),
                          DropdownMenuItem(
                            value: AppThemeMode.system,
                            child: Text(l10n.tr('theme_system')),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            settingsController.update(s.copyWith(themeMode: v));
                          }
                        },
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: Text(l10n.tr('accent_color')),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Wrap(
                          spacing: 8,
                          children: AppColors.accentPalette
                              .map(
                                (c) => GestureDetector(
                                  onTap: () => settingsController.update(
                                    s.copyWith(accentColorValue: c.toARGB32()),
                                  ),
                                  child: Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: c,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color:
                                            s.accentColorValue == c.toARGB32()
                                                ? Colors.white
                                                : Colors.transparent,
                                        width: 2.2,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: Text(l10n.tr('font_family')),
                      trailing: DropdownButton<String>(
                        value: _fontChoices.contains(s.fontFamily)
                            ? s.fontFamily
                            : 'System',
                        underline: const SizedBox.shrink(),
                        items: _fontChoices
                            .map(
                              (f) => DropdownMenuItem<String>(
                                value: f,
                                child: Text(f),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            settingsController
                                .update(s.copyWith(fontFamily: v));
                          }
                        },
                      ),
                    ),
                    _SliderTile(
                      title: l10n.tr('font_size'),
                      value: s.fontSize,
                      min: 12,
                      max: 22,
                      display: '${s.fontSize.round()}px',
                      onChanged: (v) =>
                          settingsController.update(s.copyWith(fontSize: v)),
                    ),
                    _SliderTile(
                      title: l10n.tr('line_height'),
                      value: s.lineHeight,
                      min: 1.2,
                      max: 2.0,
                      display: s.lineHeight.toStringAsFixed(1),
                      onChanged: (v) =>
                          settingsController.update(s.copyWith(lineHeight: v)),
                    ),
                    _SliderTile(
                      title: l10n.tr('corner_radius'),
                      value: s.cornerRadius,
                      min: 4,
                      max: 24,
                      display: '${s.cornerRadius.round()}',
                      onChanged: (v) => settingsController
                          .update(s.copyWith(cornerRadius: v)),
                    ),
                    ListTile(
                      title: Text(l10n.tr('ui_density')),
                      trailing: DropdownButton<UiDensity>(
                        value: s.uiDensity,
                        underline: const SizedBox.shrink(),
                        items: <DropdownMenuItem<UiDensity>>[
                          DropdownMenuItem(
                            value: UiDensity.compact,
                            child: Text(l10n.tr('density_compact')),
                          ),
                          DropdownMenuItem(
                            value: UiDensity.normal,
                            child: Text(l10n.tr('density_normal')),
                          ),
                          DropdownMenuItem(
                            value: UiDensity.comfortable,
                            child: Text(l10n.tr('density_comfortable')),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            settingsController.update(s.copyWith(uiDensity: v));
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              _SectionHeader(l10n.tr('sec_behavior')),
              Card(
                child: Column(
                  children: <Widget>[
                    ListTile(
                      title: Text(l10n.tr('hotkey_new_note')),
                      trailing: Text(
                        s.hotkeyNewNote,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: Text(l10n.tr('hotkey_screenshot')),
                      trailing: Text(
                        s.hotkeyScreenshot,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: Text(l10n.tr('launch_startup')),
                      value: s.launchOnStartup,
                      onChanged: (v) => settingsController
                          .update(s.copyWith(launchOnStartup: v)),
                    ),
                    SwitchListTile(
                      title: Text(l10n.tr('minimize_tray')),
                      value: s.minimizeToTray,
                      onChanged: (v) => settingsController
                          .update(s.copyWith(minimizeToTray: v)),
                    ),
                    _SliderTile(
                      title: l10n.tr('autosave_interval'),
                      value: s.autosaveSeconds.toDouble(),
                      min: 1,
                      max: 15,
                      divisions: 14,
                      display: '${s.autosaveSeconds}s',
                      onChanged: (v) => settingsController
                          .update(s.copyWith(autosaveSeconds: v.round())),
                    ),
                    ListTile(
                      title: Text(l10n.tr('sort_order')),
                      trailing: DropdownButton<NoteSortOrder>(
                        value: s.sortOrder,
                        underline: const SizedBox.shrink(),
                        items: <DropdownMenuItem<NoteSortOrder>>[
                          DropdownMenuItem(
                            value: NoteSortOrder.updatedDesc,
                            child: Text(l10n.tr('sort_updated')),
                          ),
                          DropdownMenuItem(
                            value: NoteSortOrder.createdDesc,
                            child: Text(l10n.tr('sort_created')),
                          ),
                          DropdownMenuItem(
                            value: NoteSortOrder.titleAsc,
                            child: Text(l10n.tr('sort_title')),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            settingsController.update(s.copyWith(sortOrder: v));
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              _SectionHeader(l10n.tr('sec_privacy')),
              Card(
                child: Column(
                  children: <Widget>[
                    SwitchListTile(
                      title: Text(l10n.tr('app_lock')),
                      value: s.appLockEnabled,
                      onChanged: (v) {
                        if (v) {
                          _showPinDialog(context, settingsController);
                        } else {
                          settingsController.disableAppLock();
                        }
                      },
                    ),
                    SwitchListTile(
                      title: Text(l10n.tr('biometrics')),
                      value: s.biometricsEnabled,
                      onChanged: s.appLockEnabled
                          ? (v) => settingsController
                              .update(s.copyWith(biometricsEnabled: v))
                          : null,
                    ),
                    SwitchListTile(
                      title: Text(l10n.tr('encrypt_db')),
                      value: s.encryptDatabase,
                      onChanged: (v) => settingsController
                          .update(s.copyWith(encryptDatabase: v)),
                    ),
                    SwitchListTile(
                      title: Text(l10n.tr('incognito_mode')),
                      value: s.incognitoScreenshot,
                      onChanged: (v) => settingsController
                          .update(s.copyWith(incognitoScreenshot: v)),
                    ),
                  ],
                ),
              ),
              _SectionHeader(l10n.tr('sec_lang_access')),
              Card(
                child: Column(
                  children: <Widget>[
                    ListTile(
                      title: Text(l10n.tr('language')),
                      trailing: DropdownButton<String>(
                        value: s.languageCode,
                        underline: const SizedBox.shrink(),
                        items: const <DropdownMenuItem<String>>[
                          DropdownMenuItem(
                            value: 'ar',
                            child: Text('العربية (RTL)'),
                          ),
                          DropdownMenuItem(
                            value: 'en',
                            child: Text('English (LTR)'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            settingsController
                                .update(s.copyWith(languageCode: v));
                          }
                        },
                      ),
                    ),
                    SwitchListTile(
                      title: Text(l10n.tr('high_contrast')),
                      value: s.highContrast,
                      onChanged: (v) => settingsController
                          .update(s.copyWith(highContrast: v)),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 6, top: 14, bottom: 6),
      child: Text(
        title,
        style: TextStyle(
          color: Theme.of(context).colorScheme.primary,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _SliderTile extends StatelessWidget {
  const _SliderTile({
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.display,
    required this.onChanged,
    this.divisions,
  });

  final String title;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final String display;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(title)),
              Text(display, style: Theme.of(context).textTheme.labelMedium),
            ],
          ),
          Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
