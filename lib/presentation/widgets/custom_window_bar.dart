import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localizations.dart';
import '../../data/services/desktop_window_service.dart';

/// Minimalist custom frameless window/app bar matching the dark-mode reference:
/// subtle "Notes" title plus Close, Minimize, and More Options controls.
class CustomWindowBar extends StatelessWidget {
  const CustomWindowBar({
    super.key,
    required this.onOpenSettings,
    required this.onOpenTrash,
    required this.onToggleLanguage,
    required this.onImportBackup,
    required this.onExportBackup,
    required this.onLockNow,
    this.showLockAction = false,
  });

  final VoidCallback onOpenSettings;
  final VoidCallback onOpenTrash;
  final VoidCallback onToggleLanguage;
  final VoidCallback onImportBackup;
  final VoidCallback onExportBackup;
  final VoidCallback onLockNow;
  final bool showLockAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onPanStart: (_) => DesktopWindowService.instance.startDrag(),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
        ),
        child: Row(
          children: <Widget>[
            // More options menu (start side in RTL/LTR)
            PopupMenuButton<String>(
              tooltip: l10n.tr('more'),
              icon: Icon(Icons.more_horiz, color: fg, size: 20),
              onSelected: (value) {
                switch (value) {
                  case 'settings':
                    onOpenSettings();
                    break;
                  case 'trash':
                    onOpenTrash();
                    break;
                  case 'lang':
                    onToggleLanguage();
                    break;
                  case 'export_json':
                    onExportBackup();
                    break;
                  case 'import_json':
                    onImportBackup();
                    break;
                  case 'lock':
                    onLockNow();
                    break;
                }
              },
              itemBuilder: (context) => <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  value: 'settings',
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.tune_rounded, size: 18),
                      const SizedBox(width: 10),
                      Text(l10n.tr('settings')),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'trash',
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.delete_outline_rounded, size: 18),
                      const SizedBox(width: 10),
                      Text(l10n.tr('trash')),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'lang',
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.translate_rounded, size: 18),
                      const SizedBox(width: 10),
                      Text(l10n.isArabic ? 'English (LTR)' : 'العربية (RTL)'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem<String>(
                  value: 'export_json',
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.backup_outlined, size: 18),
                      const SizedBox(width: 10),
                      Text(l10n.tr('export_json')),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'import_json',
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.restore_page_outlined, size: 18),
                      const SizedBox(width: 10),
                      Text(l10n.tr('import')),
                    ],
                  ),
                ),
                if (showLockAction)
                  PopupMenuItem<String>(
                    value: 'lock',
                    child: Row(
                      children: <Widget>[
                        const Icon(Icons.lock_outline_rounded, size: 18),
                        const SizedBox(width: 10),
                        Text(l10n.tr('app_lock')),
                      ],
                    ),
                  ),
              ],
            ),
            const Spacer(),
            // Subtle "Notes" title matching reference header
            Text(
              l10n.tr('app_title'),
              style: TextStyle(
                color: fg.withValues(alpha: 0.9),
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.4,
              ),
            ),
            const Spacer(),
            // Window minimize & close controls
            IconButton(
              tooltip: l10n.tr('minimize'),
              icon: Icon(Icons.remove_rounded, color: fg, size: 18),
              splashRadius: 16,
              onPressed: () => DesktopWindowService.instance.minimize(),
            ),
            IconButton(
              tooltip: l10n.tr('close'),
              icon: Icon(Icons.close_rounded, color: fg, size: 18),
              splashRadius: 16,
              onPressed: () => DesktopWindowService.instance.closeOrHide(),
            ),
          ],
        ),
      ),
    );
  }
}
