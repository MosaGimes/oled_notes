import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../data/models/note.dart';
import '../../data/services/desktop_window_service.dart';
import '../controllers/notes_controller.dart';

/// Compact always-on-top floating sticky note mode with adjustable opacity.
class StickyNoteScreen extends StatefulWidget {
  const StickyNoteScreen({
    super.key,
    required this.note,
    required this.notesController,
  });

  final Note note;
  final NotesController notesController;

  @override
  State<StickyNoteScreen> createState() => _StickyNoteScreenState();
}

class _StickyNoteScreenState extends State<StickyNoteScreen> {
  late final TextEditingController _bodyController;
  double _opacity = 0.92;

  @override
  void initState() {
    super.initState();
    _bodyController = TextEditingController(text: widget.note.content);
    DesktopWindowService.instance.enterStickyMode(opacity: _opacity);
  }

  Future<void> _exit() async {
    await widget.notesController.saveNote(
      widget.note.copyWith(content: _bodyController.text),
    );
    await DesktopWindowService.instance.exitStickyMode();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _exit();
      },
      child: Opacity(
        opacity: _opacity,
        child: Scaffold(
          backgroundColor: Color(widget.note.colorValue),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            automaticallyImplyLeading: false,
            titleSpacing: 12,
            title: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onPanStart: (_) => DesktopWindowService.instance.startDrag(),
              child: Text(
                widget.note.title.isEmpty
                    ? l10n.tr('sticky_mode')
                    : widget.note.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13.5),
              ),
            ),
            actions: <Widget>[
              IconButton(
                tooltip: l10n.tr('exit_sticky'),
                icon: const Icon(Icons.open_in_full_rounded, size: 17),
                onPressed: _exit,
              ),
            ],
          ),
          body: Column(
            children: <Widget>[
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: TextField(
                    controller: _bodyController,
                    maxLines: null,
                    expands: true,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      filled: false,
                    ),
                    onChanged: (value) {
                      widget.notesController.saveNote(
                        widget.note.copyWith(content: value),
                      );
                    },
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.opacity_rounded, size: 15),
                    Expanded(
                      child: Slider(
                        min: 0.35,
                        max: 1.0,
                        value: _opacity,
                        onChanged: (v) {
                          setState(() => _opacity = v);
                          DesktopWindowService.instance.setOpacity(v);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
