import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localizations.dart';

/// Primary two-button action bar matching the dark-mode reference:
/// Start (Right in RTL): "+ ملاحظة"
/// End (Left in RTL): "لقطة شاشة" with camera/snip icon
class PrimaryActionBar extends StatelessWidget {
  const PrimaryActionBar({
    super.key,
    required this.onNewNote,
    required this.onScreenshot,
    required this.cornerRadius,
    required this.highContrast,
  });

  final VoidCallback onNewNote;
  final VoidCallback onScreenshot;
  final double cornerRadius;
  final bool highContrast;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.actionButton : AppColors.lightButton;
    final border = highContrast
        ? (isDark ? Colors.white : Colors.black)
        : (isDark ? AppColors.subtleBorder : AppColors.lightBorder);
    final fg = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _ActionButton(
              label: l10n.tr('new_note'),
              backgroundColor: bg,
              borderColor: border,
              foregroundColor: fg,
              cornerRadius: cornerRadius,
              highContrast: highContrast,
              onPressed: onNewNote,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _ActionButton(
              label: l10n.tr('screenshot'),
              icon: Icons.screenshot_monitor_rounded,
              backgroundColor: bg,
              borderColor: border,
              foregroundColor: fg,
              cornerRadius: cornerRadius,
              highContrast: highContrast,
              onPressed: onScreenshot,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.backgroundColor,
    required this.borderColor,
    required this.foregroundColor,
    required this.cornerRadius,
    required this.highContrast,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final Color backgroundColor;
  final Color borderColor;
  final Color foregroundColor;
  final double cornerRadius;
  final bool highContrast;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(cornerRadius),
        side: BorderSide(
          color: borderColor,
          width: highContrast ? 1.6 : 0.9,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(cornerRadius),
        hoverColor: AppColors.actionButtonHover,
        onTap: onPressed,
        child: SizedBox(
          height: 44,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 17, color: foregroundColor),
                const SizedBox(width: 7),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foregroundColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
