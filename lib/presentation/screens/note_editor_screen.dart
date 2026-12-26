import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/utils/debouncer.dart';
import '../../data/models/note.dart';
import '../../data/services/export_import_service.dart';
import '../../data/services/screenshot_service.dart';
import '../controllers/notes_controller.dart';
import '../controllers/settings_controller.dart';
import 'screenshot_editor_screen.dart';
import 'sticky_note_screen.dart';
import 'version_history_screen.dart';

/// Full-featured OLED note editor with Markdown preview, checklists, tags,
/// color-coding, folders, inline screenshot capture, version history, and export.
class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({
    super.key,
    required this.note,
    required this.notesController,
    required this.settingsController,
    required this.screenshotService,
    required this.exportService,
  });

  final Note note;
  final NotesController notesController;
  final SettingsController settingsController;
  final ScreenshotService screenshotService;
  final ExportImportService exportService;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  final Uuid _uuid = const Uuid();
  late Note _note;
  late TextEditingController _titleController;
  late TextEditingController _bodyController;
  late Debouncer _autosave;

  bool _isPreview = false;
  bool _saving = false;
  bool _hasEditedSinceSnapshot = false;

  @override
  void initState() {
    super.initState();
    _note = widget.note;
    _titleController = TextEditingController(text: _note.title);
    _bodyController = TextEditingController(text: _note.content);
    _autosave = Debouncer(
      duration: Duration(
        seconds: widget.settingsController.settings.autosaveSeconds,
      ),
    );
  }

  void _scheduleAutosave() {
    setState(() {
      _saving = true;
      _hasEditedSinceSnapshot = true;
    });
    _autosave.duration = Duration(
      seconds: widget.settingsController.settings.autosaveSeconds,
    );
    _autosave.run(() => _persist(saveVersion: false));
  }

  Future<void> _persist({bool saveVersion = false}) async {
    _note = _note.copyWith(
      title: _titleController.text,
      content: _bodyController.text,
    );
    await widget.notesController.saveNote(_note, saveVersion: saveVersion);
    if (mounted) {
      setState(() => _saving = false);
    }
  }

  Future<void> _captureAndAttach() async {
    final incognito = widget.settingsController.settings.incognitoScreenshot;
    final rawPath = await widget.screenshotService.captureRegion(
      incognito: incognito,
    );
    if (rawPath == null || !mounted) return;

    final annotatedPath = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => ScreenshotEditorScreen(
          imagePath: rawPath,
          incognito: incognito,
          screenshotService: widget.screenshotService,
        ),
      ),
    );
    if (annotatedPath == null) return;
    setState(() {
      _note = _note.copyWith(
        attachmentPaths: <String>[..._note.attachmentPaths, annotatedPath],
      );
    });
    await _persist();
  }

  Future<void> _addTagDialog() async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final tag = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.tr('add_tag')),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: l10n.tr('tag_hint')),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: Text(l10n.tr('save')),
          ),
        ],
      ),
    );
    if (tag == null || tag.isEmpty) return;
    if (_note.tags.contains(tag)) return;
    setState(() {
      _note = _note.copyWith(tags: <String>[..._note.tags, tag]);
    });
    await _persist();
  }

  Future<void> _addChecklistItem() async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.tr('add_todo')),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: l10n.tr('todo_hint')),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: Text(l10n.tr('save')),
          ),
        ],
      ),
    );
    if (text == null || text.isEmpty) return;
    setState(() {
      _note = _note.copyWith(
        checklist: <ChecklistItem>[
          ..._note.checklist,
          ChecklistItem(id: _uuid.v4(), text: text),
        ],
      );
    });
    await _persist();
  }

  Future<void> _handleExport(String format) async {
    final l10n = AppLocalizations.of(context);
    await _persist(saveVersion: _hasEditedSinceSnapshot);
    String path;
    switch (format) {
      case 'md':
        path = await widget.exportService.exportNoteMarkdown(_note);
        break;
      case 'html':
        path = await widget.exportService.exportNoteHtml(_note);
        break;
      case 'pdf':
      default:
        path = await widget.exportService.exportNotePdf(_note);
        break;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${l10n.tr('export_success')}: $path')),
    );
  }

  @override
  void dispose() {
    _autosave.cancel();
    if (_hasEditedSinceSnapshot) {
      widget.notesController.saveNote(
        _note.copyWith(
          title: _titleController.text,
          content: _bodyController.text,
        ),
        saveVersion: true,
      );
    }
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final folders = widget.notesController.folders;
    final bg = Theme.of(context).brightness == Brightness.dark
        ? Color(_note.colorValue)
        : Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          _saving ? l10n.tr('saving') : l10n.tr('saved'),
          style: Theme.of(context).textTheme.labelMedium,
        ),
        actions: <Widget>[
          IconButton(
            tooltip: _isPreview ? l10n.tr('edit') : l10n.tr('preview'),
            icon: Icon(
              _isPreview ? Icons.edit_outlined : Icons.visibility_outlined,
            ),
            onPressed: () => setState(() => _isPreview = !_isPreview),
          ),
          IconButton(
            tooltip: l10n.tr('screenshot'),
            icon: const Icon(Icons.screenshot_monitor_rounded),
            onPressed: _captureAndAttach,
          ),
          IconButton(
            tooltip: l10n.tr('sticky_mode'),
            icon: const Icon(Icons.picture_in_picture_alt_rounded),
            onPressed: () async {
              await _persist();
              if (!mounted) return;
              await Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => StickyNoteScreen(
                    note: _note,
                    notesController: widget.notesController,
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: _note.isPinned ? l10n.tr('unpin') : l10n.tr('pin'),
            icon: Icon(
              _note.isPinned
                  ? Icons.push_pin_rounded
                  : Icons.push_pin_outlined,
            ),
            onPressed: () async {
              setState(() => _note = _note.copyWith(isPinned: !_note.isPinned));
              await _persist();
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              switch (value) {
                case 'history':
                  await _persist();
                  if (!mounted) return;
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => VersionHistoryScreen(
                        note: _note,
                        notesController: widget.notesController,
                        onRestore: (v) async {
                          _titleController.text = v.title;
                          _bodyController.text = v.content;
                          await widget.notesController.restoreVersion(_note, v);
                          setState(() {
                            _note = _note.copyWith(
                              title: v.title,
                              content: v.content,
                            );
                          });
                        },
                      ),
                    ),
                  );
                  break;
                case 'export_md':
                  await _handleExport('md');
                  break;
                case 'export_pdf':
                  await _handleExport('pdf');
                  break;
                case 'export_html':
                  await _handleExport('html');
                  break;
                case 'delete':
                  await widget.notesController.moveToTrash(_note);
                  if (mounted) Navigator.of(context).pop();
                  break;
              }
            },
            itemBuilder: (context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'history',
                child: Text(l10n.tr('history')),
              ),
              const PopupMenuDivider(),
              PopupMenuItem<String>(
                value: 'export_md',
                child: Text(l10n.tr('export_md')),
              ),
              PopupMenuItem<String>(
                value: 'export_pdf',
                child: Text(l10n.tr('export_pdf')),
              ),
              PopupMenuItem<String>(
                value: 'export_html',
                child: Text(l10n.tr('export_html')),
              ),
              const PopupMenuDivider(),
              PopupMenuItem<String>(
                value: 'delete',
                child: Text(l10n.tr('delete')),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: <Widget>[
          TextField(
            controller: _titleController,
            onChanged: (_) => _scheduleAutosave(),
            style: Theme.of(context).textTheme.headlineSmall,
            decoration: InputDecoration(
              hintText: l10n.tr('note_title_hint'),
              border: InputBorder.none,
              filled: false,
            ),
          ),
          const SizedBox(height: 6),
          // Color-coding & folder selector row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                ...AppColors.noteColorValues.map(
                  (c) => Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: GestureDetector(
                      onTap: () async {
                        setState(() => _note = _note.copyWith(colorValue: c));
                        await _persist();
                      },
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: Color(c),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _note.colorValue == c
                                ? Theme.of(context).colorScheme.primary
                                : AppColors.subtleBorder,
                            width: _note.colorValue == c ? 2.2 : 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (folders.isNotEmpty) ...<Widget>[
                  const SizedBox(width: 8),
                  DropdownButtonHideUnderline(
                    child: DropdownButton<String?>(
                      value: _note.folderId,
                      hint: Text(l10n.tr('folders')),
                      items: <DropdownMenuItem<String?>>[
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(l10n.tr('all_notes')),
                        ),
                        ...folders.map(
                          (f) => DropdownMenuItem<String?>(
                            value: f.id,
                            child: Text(f.name),
                          ),
                        ),
                      ],
                      onChanged: (value) async {
                        setState(() => _note = _note.copyWith(folderId: value));
                        await _persist();
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          // Tags row
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              ..._note.tags.map(
                (tag) => InputChip(
                  label: Text('#$tag'),
                  onDeleted: () async {
                    setState(() {
                      _note = _note.copyWith(
                        tags: List<String>.from(_note.tags)..remove(tag),
                      );
                    });
                    await _persist();
                  },
                ),
              ),
              ActionChip(
                avatar: const Icon(Icons.add, size: 16),
                label: Text(l10n.tr('add_tag')),
                onPressed: _addTagDialog,
              ),
              ActionChip(
                avatar: const Icon(Icons.check_box_outlined, size: 16),
                label: Text(l10n.tr('add_todo')),
                onPressed: _addChecklistItem,
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Interactive checklist
          if (_note.checklist.isNotEmpty) ...<Widget>[
            ..._note.checklist.map(
              (item) => CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                value: item.isDone,
                title: Text(
                  item.text,
                  style: TextStyle(
                    decoration:
                        item.isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                secondary: IconButton(
                  icon: const Icon(Icons.close, size: 16),
                  onPressed: () async {
                    setState(() {
                      _note = _note.copyWith(
                        checklist: _note.checklist
                            .where((c) => c.id != item.id)
                            .toList(),
                      );
                    });
                    await _persist();
                  },
                ),
                onChanged: (checked) async {
                  setState(() {
                    _note = _note.copyWith(
                      checklist: _note.checklist
                          .map((c) => c.id == item.id
                              ? c.copyWith(isDone: checked ?? false)
                              : c)
                          .toList(),
                    );
                  });
                  await _persist();
                },
              ),
            ),
            const Divider(),
          ],
          // Markdown Editor or Preview
          if (_isPreview)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: MarkdownBody(
                data: _bodyController.text.isEmpty
                    ? l10n.tr('note_body_hint')
                    : _bodyController.text,
              ),
            )
          else
            TextField(
              controller: _bodyController,
              maxLines: null,
              minLines: 10,
              onChanged: (_) => _scheduleAutosave(),
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: InputDecoration(
                hintText: l10n.tr('note_body_hint'),
                border: InputBorder.none,
                filled: false,
              ),
            ),
          // Attached screenshots
          if (_note.attachmentPaths.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            ..._note.attachmentPaths.map(
              (path) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Stack(
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: File(path).existsSync()
                          ? Image.file(File(path), fit: BoxFit.contain)
                          : Container(
                              height: 120,
                              color: AppColors.actionButton,
                              child: const Center(
                                child: Icon(Icons.broken_image_outlined),
                              ),
                            ),
                    ),
                    PositionedDirectional(
                      top: 6,
                      end: 6,
                      child: IconButton.filled(
                        icon: const Icon(Icons.close, size: 16),
                        onPressed: () async {
                          setState(() {
                            _note = _note.copyWith(
                              attachmentPaths:
                                  List<String>.from(_note.attachmentPaths)
                                    ..remove(path),
                            );
                          });
                          await _persist();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
