import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/utils/debouncer.dart';
import '../../data/models/note.dart';
import '../../data/services/desktop_window_service.dart';
import '../../data/services/export_import_service.dart';
import '../../data/services/screenshot_service.dart';
import '../controllers/notes_controller.dart';
import '../controllers/settings_controller.dart';
import '../widgets/custom_window_bar.dart';
import '../widgets/empty_notes_illustration.dart';
import '../widgets/note_card.dart';
import '../widgets/primary_action_bar.dart';
import 'note_editor_screen.dart';
import 'screenshot_editor_screen.dart';
import 'settings_screen.dart';
import 'trash_screen.dart';

/// Main OLED Notes screen replicating the minimalist dark-mode reference layout
/// with instant RTL/LTR switching, one-click screenshot, search, folders & tags.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.notesController,
    required this.settingsController,
    required this.screenshotService,
    required this.exportService,
  });

  final NotesController notesController;
  final SettingsController settingsController;
  final ScreenshotService screenshotService;
  final ExportImportService exportService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  final Debouncer _searchDebounce =
      Debouncer(duration: const Duration(milliseconds: 140));

  @override
  void initState() {
    super.initState();
    DesktopWindowService.instance.onGlobalNewNote = _createNewNote;
    DesktopWindowService.instance.onGlobalScreenshot = _captureScreenshot;
  }

  Future<void> _createNewNote({List<String> attachments = const <String>[]}) async {
    final note = await widget.notesController.createNote(
      attachmentPaths: attachments,
    );
    if (!mounted) return;
    await _openNote(note);
  }

  Future<void> _openNote(Note note) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NoteEditorScreen(
          note: note,
          notesController: widget.notesController,
          settingsController: widget.settingsController,
          screenshotService: widget.screenshotService,
          exportService: widget.exportService,
        ),
      ),
    );
  }

  Future<void> _captureScreenshot() async {
    final l10n = AppLocalizations.of(context);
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
    if (annotatedPath == null || !mounted) return;

    final activeNotes = widget.notesController.visibleNotes;
    if (activeNotes.isEmpty) {
      await _createNewNote(attachments: <String>[annotatedPath]);
      return;
    }

    // Let user attach to a new note or any existing note.
    final chosen = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.tr('choose_note')),
        children: <Widget>[
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop('__NEW__'),
            child: Row(
              children: <Widget>[
                const Icon(Icons.add_circle_outline_rounded, size: 18),
                const SizedBox(width: 8),
                Text(l10n.tr('new_note_with_shot')),
              ],
            ),
          ),
          const Divider(),
          ...activeNotes.take(8).map(
                (n) => SimpleDialogOption(
                  onPressed: () => Navigator.of(context).pop(n.id),
                  child: Text(
                    n.title.trim().isEmpty ? '...' : n.title.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
        ],
      ),
    );

    if (chosen == null) return;
    if (chosen == '__NEW__') {
      await _createNewNote(attachments: <String>[annotatedPath]);
    } else {
      await widget.notesController.attachImageToNote(chosen, annotatedPath);
      final target = widget.notesController.allNotes
          .firstWhere((n) => n.id == chosen);
      if (mounted) await _openNote(target);
    }
  }

  Future<void> _createFolderDialog() async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.tr('new_folder')),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(hintText: l10n.tr('folder_name')),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(ctrl.text.trim()),
            child: Text(l10n.tr('save')),
          ),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      await widget.notesController.createFolder(name);
    }
  }

  Future<void> _exportBackup() async {
    final l10n = AppLocalizations.of(context);
    final path = await widget.exportService.exportJsonBackup(
      notes: widget.notesController.allNotes,
      folders: widget.notesController.folders,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${l10n.tr('export_success')}: $path')),
    );
  }

  Future<void> _importBackup() async {
    final l10n = AppLocalizations.of(context);
    final data = await widget.exportService.importJsonBackup();
    if (data == null) return;
    await widget.notesController.replaceFromBackup(
      notes: data.notes,
      folders: data.folders,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.tr('backup_restored'))),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            SettingsScreen(settingsController: widget.settingsController),
      ),
    );
  }

  void _openTrash() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TrashScreen(notesController: widget.notesController),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    _searchDebounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Shortcuts(
      shortcuts: <LogicalKeySet, Intent>{
        LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyN):
            const _NewNoteIntent(),
        LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.shift,
            LogicalKeyboardKey.keyS): const _ScreenshotIntent(),
        LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyF):
            const _SearchIntent(),
        LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.comma):
            const _SettingsIntent(),
        LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.shift,
            LogicalKeyboardKey.keyT): const _TrashIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _NewNoteIntent: CallbackAction<_NewNoteIntent>(
            onInvoke: (_) => _createNewNote(),
          ),
          _ScreenshotIntent: CallbackAction<_ScreenshotIntent>(
            onInvoke: (_) => _captureScreenshot(),
          ),
          _SearchIntent: CallbackAction<_SearchIntent>(
            onInvoke: (_) => _searchFocus.requestFocus(),
          ),
          _SettingsIntent: CallbackAction<_SettingsIntent>(
            onInvoke: (_) => _openSettings(),
          ),
          _TrashIntent: CallbackAction<_TrashIntent>(
            onInvoke: (_) => _openTrash(),
          ),
        },
        child: FocusTraversalGroup(
          child: Scaffold(
            body: SafeArea(
              child: ListenableBuilder(
                listenable: Listenable.merge(<Listenable>[
                  widget.notesController,
                  widget.settingsController,
                ]),
                builder: (context, _) {
                  final s = widget.settingsController.settings;
                  widget.notesController.setSortOrder(s.sortOrder);
                  final notes = widget.notesController.visibleNotes;
                  final hasAnyNotes = widget.notesController.allNotes
                      .any((n) => !n.isTrashed);
                  final folders = widget.notesController.folders;
                  final tags = widget.notesController.allTags;

                  return Column(
                    children: <Widget>[
                      CustomWindowBar(
                        onOpenSettings: _openSettings,
                        onOpenTrash: _openTrash,
                        onToggleLanguage:
                            widget.settingsController.toggleLanguage,
                        onExportBackup: _exportBackup,
                        onImportBackup: _importBackup,
                        onLockNow: widget.settingsController.lockNow,
                        showLockAction: s.appLockEnabled,
                      ),
                      PrimaryActionBar(
                        onNewNote: _createNewNote,
                        onScreenshot: _captureScreenshot,
                        cornerRadius: s.cornerRadius,
                        highContrast: s.highContrast,
                      ),
                      if (hasAnyNotes) ...<Widget>[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 2, 14, 6),
                          child: TextField(
                            controller: _searchController,
                            focusNode: _searchFocus,
                            onChanged: (v) => _searchDebounce.run(
                              () => widget.notesController.setSearchQuery(v),
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              prefixIcon:
                                  const Icon(Icons.search_rounded, size: 19),
                              hintText: l10n.tr('search_hint'),
                              suffixIcon: _searchController.text.isEmpty
                                  ? null
                                  : IconButton(
                                      icon: const Icon(Icons.close, size: 16),
                                      onPressed: () {
                                        _searchController.clear();
                                        widget.notesController
                                            .setSearchQuery('');
                                      },
                                    ),
                            ),
                          ),
                        ),
                        // Folders & Tags filter bar
                        SizedBox(
                          height: 36,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            children: <Widget>[
                              Padding(
                                padding:
                                    const EdgeInsetsDirectional.only(end: 6),
                                child: FilterChip(
                                  label: Text(l10n.tr('all_notes')),
                                  selected: widget
                                          .notesController.selectedFolderId ==
                                      null,
                                  onSelected: (_) => widget.notesController
                                      .selectFolder(null),
                                ),
                              ),
                              ...folders.map(
                                (f) => Padding(
                                  padding:
                                      const EdgeInsetsDirectional.only(end: 6),
                                  child: FilterChip(
                                    label: Text(f.name),
                                    selected: widget.notesController
                                            .selectedFolderId ==
                                        f.id,
                                    onSelected: (_) => widget.notesController
                                        .selectFolder(f.id),
                                  ),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsetsDirectional.only(end: 6),
                                child: ActionChip(
                                  avatar: const Icon(
                                    Icons.create_new_folder_outlined,
                                    size: 15,
                                  ),
                                  label: Text(l10n.tr('new_folder')),
                                  onPressed: _createFolderDialog,
                                ),
                              ),
                              ...tags.map(
                                (tag) => Padding(
                                  padding:
                                      const EdgeInsetsDirectional.only(end: 6),
                                  child: FilterChip(
                                    label: Text('#$tag'),
                                    selected:
                                        widget.notesController.selectedTag ==
                                            tag,
                                    onSelected: (_) =>
                                        widget.notesController.selectTag(tag),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                      ],
                      // Main content: Empty state illustration OR lazy-loaded notes list
                      Expanded(
                        child: notes.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 32,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      const EmptyNotesIllustration(size: 138),
                                      const SizedBox(height: 18),
                                      Text(
                                        l10n.tr('empty_hint'),
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(height: 1.55),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.fromLTRB(
                                  14,
                                  6,
                                  14,
                                  20,
                                ),
                                itemCount: notes.length,
                                itemBuilder: (context, index) {
                                  final note = notes[index];
                                  return NoteCard(
                                    note: note,
                                    cornerRadius: s.cornerRadius,
                                    highContrast: s.highContrast,
                                    onTap: () => _openNote(note),
                                    onTogglePin: () =>
                                        widget.notesController.togglePin(note),
                                    onDelete: () => widget.notesController
                                        .moveToTrash(note),
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NewNoteIntent extends Intent {
  const _NewNoteIntent();
}

class _ScreenshotIntent extends Intent {
  const _ScreenshotIntent();
}

class _SearchIntent extends Intent {
  const _SearchIntent();
}

class _SettingsIntent extends Intent {
  const _SettingsIntent();
}

class _TrashIntent extends Intent {
  const _TrashIntent();
}
