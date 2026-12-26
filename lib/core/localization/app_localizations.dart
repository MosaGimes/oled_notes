import 'package:flutter/material.dart';

/// Zero-overhead localization delegate supporting Arabic (RTL default) and English (LTR).
class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  bool get isArabic => locale.languageCode == 'ar';

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('ar'));
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  String tr(String key) {
    final map = isArabic ? _ar : _en;
    return map[key] ?? _en[key] ?? key;
  }

  static const Map<String, String> _ar = <String, String>{
    'app_title': 'Notes',
    'notes_title': 'ملاحظات',
    'new_note': '+ ملاحظة',
    'screenshot': 'لقطة شاشة',
    'empty_hint':
        "حدد '+ ملاحظة' لكتابة ملاحظة أو 'لقطة شاشة' لالتقاط لقطة شاشة بنقرة واحدة",
    'search_hint': 'بحث في الملاحظات والوسوم...',
    'all_notes': 'الكل',
    'pinned': 'مثبتة',
    'folders': 'المجلدات',
    'new_folder': 'مجلد جديد',
    'folder_name': 'اسم المجلد',
    'trash': 'سلة المهملات',
    'settings': 'الإعدادات',
    'history': 'سجل الإصدارات',
    'export': 'تصدير',
    'import': 'استيراد نسخة احتياطية',
    'export_md': 'تصدير Markdown (.md)',
    'export_pdf': 'تصدير PDF (.pdf)',
    'export_html': 'تصدير HTML (.html)',
    'export_json': 'نسخة احتياطية JSON',
    'restore': 'استعادة',
    'delete': 'حذف',
    'delete_forever': 'حذف نهائي',
    'empty_trash': 'إفراغ السلة',
    'trash_empty': 'سلة المهملات فارغة',
    'note_title_hint': 'عنوان الملاحظة',
    'note_body_hint': 'اكتب ملاحظتك هنا... يدعم Markdown وقوائم المهام.',
    'add_tag': 'إضافة وسم',
    'tag_hint': 'وسم...',
    'add_todo': 'إضافة مهمة',
    'todo_hint': 'مهمة جديدة...',
    'preview': 'معاينة',
    'edit': 'تحرير',
    'pin': 'تثبيت',
    'unpin': 'إلغاء التثبيت',
    'sticky_mode': 'ملاحظة عائمة',
    'opacity': 'الشفافية',
    'exit_sticky': 'العودة',
    'saved': 'تم الحفظ',
    'saving': 'جاري الحفظ...',
    'cancel': 'إلغاء',
    'save': 'حفظ',
    'confirm': 'تأكيد',
    'close': 'إغلاق',
    'minimize': 'تصغير',
    'more': 'خيارات إضافية',
    'no_history': 'لا توجد إصدارات سابقة بعد',
    'restore_version': 'استعادة هذا الإصدار',
    // Screenshot editor
    'screenshot_editor': 'محرر لقطة الشاشة',
    'tool_arrow': 'سهم',
    'tool_highlight': 'تمييز',
    'tool_blur': 'تمويه',
    'tool_text': 'نص',
    'tool_crop': 'قص',
    'undo': 'تراجع',
    'redo': 'إعادة',
    'attach_to_note': 'إرفاق بملاحظة',
    'new_note_with_shot': 'ملاحظة جديدة باللقطة',
    'enter_text': 'أدخل النص',
    'incognito_shot': 'وضع التخفي مفعل: لن تُنسخ للحافظة',
    // Settings
    'sec_appearance': 'المظهر',
    'theme_mode': 'السمة',
    'theme_amoled': 'أسود AMOLED',
    'theme_dark': 'داكن',
    'theme_light': 'فاتح',
    'theme_system': 'النظام',
    'accent_color': 'اللون المميز',
    'font_family': 'نوع الخط',
    'font_size': 'حجم الخط',
    'line_height': 'تباعد الأسطر',
    'corner_radius': 'استدارة الحواف',
    'ui_density': 'كثافة الواجهة',
    'density_compact': 'مضغوطة',
    'density_normal': 'عادية',
    'density_comfortable': 'مريحة',
    'sec_behavior': 'السلوك',
    'hotkey_new_note': 'اختصار ملاحظة جديدة',
    'hotkey_screenshot': 'اختصار لقطة شاشة',
    'launch_startup': 'التشغيل مع النظام',
    'minimize_tray': 'التصغير إلى شريط النظام',
    'autosave_interval': 'فاصل الحفظ التلقائي (ثوانٍ)',
    'sort_order': 'الترتيب الافتراضي',
    'sort_updated': 'آخر تعديل',
    'sort_created': 'تاريخ الإنشاء',
    'sort_title': 'العنوان',
    'sec_privacy': 'الخصوصية والأمان',
    'app_lock': 'قفل التطبيق (PIN)',
    'biometrics': 'الفتح بالبصمة / الوجه',
    'encrypt_db': 'تشفير قاعدة البيانات المحلية (AES-256)',
    'incognito_mode': 'وضع التخفي للقطات الشاشة',
    'set_pin': 'تعيين رمز PIN',
    'enter_pin': 'أدخل رمز PIN',
    'wrong_pin': 'رمز PIN غير صحيح',
    'unlock': 'فتح القفل',
    'sec_lang_access': 'اللغة وإمكانية الوصول',
    'language': 'اللغة',
    'high_contrast': 'وضع التباين العالي',
    'backup_restored': 'تمت استعادة النسخة الاحتياطية بنجاح',
    'export_success': 'تم التصدير بنجاح',
    'error_generic': 'حدث خطأ غير متوقع',
    'choose_note': 'اختر ملاحظة لإرفاق اللقطة',
    'version_saved': 'تم حفظ الإصدار',
  };

  static const Map<String, String> _en = <String, String>{
    'app_title': 'Notes',
    'notes_title': 'Notes',
    'new_note': '+ Note',
    'screenshot': 'Screenshot',
    'empty_hint':
        "Select '+ Note' to write a note or 'Screenshot' to capture a one-click screenshot",
    'search_hint': 'Search notes & tags...',
    'all_notes': 'All',
    'pinned': 'Pinned',
    'folders': 'Folders',
    'new_folder': 'New Folder',
    'folder_name': 'Folder name',
    'trash': 'Trash',
    'settings': 'Settings',
    'history': 'Version History',
    'export': 'Export',
    'import': 'Import JSON Backup',
    'export_md': 'Export Markdown (.md)',
    'export_pdf': 'Export PDF (.pdf)',
    'export_html': 'Export HTML (.html)',
    'export_json': 'Backup JSON',
    'restore': 'Restore',
    'delete': 'Delete',
    'delete_forever': 'Delete Forever',
    'empty_trash': 'Empty Trash',
    'trash_empty': 'Trash is empty',
    'note_title_hint': 'Note title',
    'note_body_hint': 'Write your note here... Markdown & checklists supported.',
    'add_tag': 'Add tag',
    'tag_hint': 'Tag...',
    'add_todo': 'Add task',
    'todo_hint': 'New task...',
    'preview': 'Preview',
    'edit': 'Edit',
    'pin': 'Pin',
    'unpin': 'Unpin',
    'sticky_mode': 'Floating Sticky',
    'opacity': 'Opacity',
    'exit_sticky': 'Back',
    'saved': 'Saved',
    'saving': 'Saving...',
    'cancel': 'Cancel',
    'save': 'Save',
    'confirm': 'Confirm',
    'close': 'Close',
    'minimize': 'Minimize',
    'more': 'More options',
    'no_history': 'No previous versions yet',
    'restore_version': 'Restore this version',
    // Screenshot editor
    'screenshot_editor': 'Screenshot Editor',
    'tool_arrow': 'Arrow',
    'tool_highlight': 'Highlight',
    'tool_blur': 'Blur',
    'tool_text': 'Text',
    'tool_crop': 'Crop',
    'undo': 'Undo',
    'redo': 'Redo',
    'attach_to_note': 'Attach to Note',
    'new_note_with_shot': 'New Note with Shot',
    'enter_text': 'Enter text',
    'incognito_shot': 'Incognito mode: not copied to clipboard',
    // Settings
    'sec_appearance': 'Appearance',
    'theme_mode': 'Theme',
    'theme_amoled': 'AMOLED Black',
    'theme_dark': 'Dark',
    'theme_light': 'Light',
    'theme_system': 'System',
    'accent_color': 'Accent Color',
    'font_family': 'Font Family',
    'font_size': 'Font Size',
    'line_height': 'Line Height',
    'corner_radius': 'Corner Radius',
    'ui_density': 'UI Density',
    'density_compact': 'Compact',
    'density_normal': 'Normal',
    'density_comfortable': 'Comfortable',
    'sec_behavior': 'Behavior',
    'hotkey_new_note': 'New Note Hotkey',
    'hotkey_screenshot': 'Screenshot Hotkey',
    'launch_startup': 'Launch on Startup',
    'minimize_tray': 'Minimize to System Tray',
    'autosave_interval': 'Autosave Interval (sec)',
    'sort_order': 'Default Sort Order',
    'sort_updated': 'Last Updated',
    'sort_created': 'Created Date',
    'sort_title': 'Title',
    'sec_privacy': 'Privacy & Security',
    'app_lock': 'App Lock (PIN)',
    'biometrics': 'Unlock with Biometrics',
    'encrypt_db': 'Encrypt Local Database (AES-256)',
    'incognito_mode': 'Incognito Screenshot Mode',
    'set_pin': 'Set PIN',
    'enter_pin': 'Enter PIN',
    'wrong_pin': 'Incorrect PIN',
    'unlock': 'Unlock',
    'sec_lang_access': 'Language & Accessibility',
    'language': 'Language',
    'high_contrast': 'High Contrast Mode',
    'backup_restored': 'Backup restored successfully',
    'export_success': 'Exported successfully',
    'error_generic': 'An unexpected error occurred',
    'choose_note': 'Choose a note to attach',
    'version_saved': 'Version saved',
  };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'ar' || locale.languageCode == 'en';

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
