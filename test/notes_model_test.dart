import 'package:flutter_test/flutter_test.dart';
import 'package:oled_notes/data/models/app_settings.dart';
import 'package:oled_notes/data/models/note.dart';
import 'package:oled_notes/data/services/export_import_service.dart';

void main() {
  group('Note & AppSettings serialization', () {
    test('Note round-trips through Map cleanly', () {
      final now = DateTime.utc(2026, 12, 26, 11, 49);
      final note = Note(
        id: 'n-1',
        title: 'ملاحظة سريعة',
        content: 'محتوى تجريبي مع **Markdown**',
        checklist: const <ChecklistItem>[
          ChecklistItem(id: 'c-1', text: 'مهمة 1', isDone: true),
          ChecklistItem(id: 'c-2', text: 'مهمة 2', isDone: false),
        ],
        tags: const <String>['عمل', 'سريع'],
        isPinned: true,
        createdAt: now,
        updatedAt: now,
      );

      final restored = Note.fromMap(note.toMap());
      expect(restored.id, note.id);
      expect(restored.title, note.title);
      expect(restored.content, note.content);
      expect(restored.checklist.length, 2);
      expect(restored.checklist.first.isDone, true);
      expect(restored.tags, note.tags);
      expect(restored.isPinned, true);
    });

    test('AppSettings defaults to AMOLED Arabic RTL', () {
      const defaults = AppSettings();
      expect(defaults.themeMode, AppThemeMode.amoled);
      expect(defaults.languageCode, 'ar');
      final restored = AppSettings.fromMap(defaults.toMap());
      expect(restored.themeMode, AppThemeMode.amoled);
      expect(restored.languageCode, 'ar');
    });

    test('Markdown exporter formats title, tags, and checklist', () {
      final now = DateTime.now();
      final service = ExportImportService();
      final md = service.formatAsMarkdown(
        Note(
          id: '1',
          title: 'Hello',
          content: 'Body line',
          tags: const <String>['oled'],
          checklist: const <ChecklistItem>[
            ChecklistItem(id: '1', text: 'Done task', isDone: true),
          ],
          createdAt: now,
          updatedAt: now,
        ),
      );
      expect(md, contains('# Hello'));
      expect(md, contains('#oled'));
      expect(md, contains('- [x] Done task'));
    });
  });
}
