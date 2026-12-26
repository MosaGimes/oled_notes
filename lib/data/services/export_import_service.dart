import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/folder.dart';
import '../models/note.dart';

/// Handles offline export to Markdown, PDF, HTML, and full JSON backup/restore.
class ExportImportService {
  Future<Directory> _exportDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'OLED_Notes_Exports'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  String _safeName(String title) {
    final clean = title.trim().replaceAll(RegExp(r'[^\w\u0600-\u06FF\-]+'), '_');
    return clean.isEmpty ? 'note' : clean.substring(0, clean.length.clamp(1, 48));
  }

  String formatAsMarkdown(Note note) {
    final buffer = StringBuffer();
    if (note.title.trim().isNotEmpty) {
      buffer.writeln('# ${note.title.trim()}');
      buffer.writeln();
    }
    if (note.tags.isNotEmpty) {
      buffer.writeln('Tags: ${note.tags.map((t) => '#$t').join(' ')}');
      buffer.writeln();
    }
    if (note.content.trim().isNotEmpty) {
      buffer.writeln(note.content.trim());
      buffer.writeln();
    }
    if (note.checklist.isNotEmpty) {
      for (final item in note.checklist) {
        buffer.writeln('- [${item.isDone ? 'x' : ' '}] ${item.text}');
      }
      buffer.writeln();
    }
    if (note.attachmentPaths.isNotEmpty) {
      for (final path in note.attachmentPaths) {
        buffer.writeln('![attachment]($path)');
      }
    }
    return buffer.toString().trimRight();
  }

  Future<String> exportNoteMarkdown(Note note) async {
    final dir = await _exportDir();
    final file = File(p.join(dir.path, '${_safeName(note.title)}.md'));
    await file.writeAsString(formatAsMarkdown(note), flush: true);
    return file.path;
  }

  Future<String> exportNoteHtml(Note note) async {
    final dir = await _exportDir();
    final file = File(p.join(dir.path, '${_safeName(note.title)}.html'));
    final escapedTitle = const HtmlEscape().convert(
      note.title.isEmpty ? 'Untitled Note' : note.title,
    );
    final escapedBody =
        const HtmlEscape().convert(note.content).replaceAll('\n', '<br>');
    final todos = note.checklist
        .map(
          (i) =>
              '<li><input type="checkbox" ${i.isDone ? 'checked' : ''} disabled> '
              '${const HtmlEscape().convert(i.text)}</li>',
        )
        .join();
    final html = '''<!DOCTYPE html>
<html lang="ar" dir="auto">
<head>
<meta charset="utf-8">
<title>$escapedTitle</title>
<style>
  body { background:#000; color:#f5f5f5; font-family:system-ui,sans-serif; max-width:740px; margin:2rem auto; padding:1.5rem; line-height:1.65; }
  h1 { border-bottom:1px solid #2e2e2e; padding-bottom:.5rem; }
  ul { list-style:none; padding:0; }
  .tags { color:#00bcd4; font-size:.9rem; margin-bottom:1rem; }
</style>
</head>
<body>
<h1>$escapedTitle</h1>
${note.tags.isNotEmpty ? '<div class="tags">${note.tags.map((t) => '#${const HtmlEscape().convert(t)}').join(' ')}</div>' : ''}
<div>$escapedBody</div>
${todos.isNotEmpty ? '<ul>$todos</ul>' : ''}
</body>
</html>''';
    await file.writeAsString(html, flush: true);
    return file.path;
  }

  Future<String> exportNotePdf(Note note) async {
    final dir = await _exportDir();
    final file = File(p.join(dir.path, '${_safeName(note.title)}.pdf'));
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => <pw.Widget>[
          if (note.title.isNotEmpty)
            pw.Header(
              level: 0,
              child: pw.Text(
                note.title,
                style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
              ),
            ),
          if (note.tags.isNotEmpty)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 10),
              child: pw.Text(
                note.tags.map((t) => '#$t').join('  '),
                style: const pw.TextStyle(color: PdfColors.teal700, fontSize: 11),
              ),
            ),
          if (note.content.isNotEmpty)
            pw.Text(note.content, style: const pw.TextStyle(fontSize: 12)),
          if (note.checklist.isNotEmpty) ...<pw.Widget>[
            pw.SizedBox(height: 12),
            ...note.checklist.map(
              (item) => pw.Text(
                '[${item.isDone ? 'X' : ' '}] ${item.text}',
                style: const pw.TextStyle(fontSize: 12),
              ),
            ),
          ],
        ],
      ),
    );
    await file.writeAsBytes(await doc.save(), flush: true);
    return file.path;
  }

  Future<String> exportJsonBackup({
    required List<Note> notes,
    required List<NoteFolder> folders,
  }) async {
    final dir = await _exportDir();
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final file = File(p.join(dir.path, 'oled_notes_backup_$timestamp.json'));
    final payload = <String, dynamic>{
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'folders': folders.map((e) => e.toMap()).toList(),
      'notes': notes.map((e) => e.toMap()).toList(),
    };
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(payload),
      flush: true,
    );
    return file.path;
  }

  Future<({List<Note> notes, List<NoteFolder> folders})?>
      importJsonBackup() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const <String>['json'],
    );
    if (picked == null || picked.files.single.path == null) return null;

    final raw = await File(picked.files.single.path!).readAsString();
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final notes = (map['notes'] as List<dynamic>? ?? const <dynamic>[])
        .map((e) => Note.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
    final folders = (map['folders'] as List<dynamic>? ?? const <dynamic>[])
        .map((e) => NoteFolder.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
    return (notes: notes, folders: folders);
  }
}
