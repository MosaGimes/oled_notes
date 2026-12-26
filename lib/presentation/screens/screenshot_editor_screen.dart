import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localizations.dart';
import '../../data/services/screenshot_service.dart';

enum AnnotationTool { arrow, highlight, blur, text, crop }

class _AnnotationStroke {
  _AnnotationStroke({
    required this.tool,
    required this.color,
    required this.points,
    this.text,
  });

  final AnnotationTool tool;
  final Color color;
  final List<Offset> points;
  final String? text;
}

/// Lightweight built-in screenshot annotation editor supporting:
/// arrows, freehand highlighter, blur/redaction box, text labels, and crop box.
class ScreenshotEditorScreen extends StatefulWidget {
  const ScreenshotEditorScreen({
    super.key,
    required this.imagePath,
    required this.incognito,
    required this.screenshotService,
  });

  final String imagePath;
  final bool incognito;
  final ScreenshotService screenshotService;

  @override
  State<ScreenshotEditorScreen> createState() => _ScreenshotEditorScreenState();
}

class _ScreenshotEditorScreenState extends State<ScreenshotEditorScreen> {
  final GlobalKey _boundaryKey = GlobalKey();
  final List<_AnnotationStroke> _strokes = <_AnnotationStroke>[];
  final List<_AnnotationStroke> _redoStack = <_AnnotationStroke>[];

  AnnotationTool _tool = AnnotationTool.arrow;
  Color _activeColor = const Color(0xFFFFD54F);
  _AnnotationStroke? _current;
  Rect? _cropRect;
  bool _saving = false;

  static const List<Color> _colors = <Color>[
    Color(0xFFFFD54F), // Yellow
    Color(0xFF00BCD4), // Cyan
    Color(0xFFFF5252), // Red
    Color(0xFF69F0AE), // Green
    Colors.white,
  ];

  Future<void> _onPanStart(DragStartDetails details) async {
    final pos = details.localPosition;
    if (_tool == AnnotationTool.text) {
      await _promptTextAt(pos);
      return;
    }
    setState(() {
      _current = _AnnotationStroke(
        tool: _tool,
        color: _activeColor,
        points: <Offset>[pos],
      );
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_current == null) return;
    setState(() {
      final pos = details.localPosition;
      if (_current!.tool == AnnotationTool.highlight) {
        _current!.points.add(pos);
      } else {
        if (_current!.points.length > 1) {
          _current!.points[1] = pos;
        } else {
          _current!.points.add(pos);
        }
      }
      if (_current!.tool == AnnotationTool.crop && _current!.points.length >= 2) {
        _cropRect = Rect.fromPoints(_current!.points[0], _current!.points[1]);
      }
    });
  }

  void _onPanEnd(DragEndDetails _) {
    if (_current == null) return;
    setState(() {
      if (_current!.tool != AnnotationTool.crop) {
        _strokes.add(_current!);
        _redoStack.clear();
      }
      _current = null;
    });
  }

  Future<void> _promptTextAt(Offset pos) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.tr('enter_text')),
        content: TextField(controller: controller, autofocus: true),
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
    if (text != null && text.isNotEmpty) {
      setState(() {
        _strokes.add(
          _AnnotationStroke(
            tool: AnnotationTool.text,
            color: _activeColor,
            points: <Offset>[pos],
            text: text,
          ),
        );
        _redoStack.clear();
      });
    }
  }

  void _undo() {
    if (_strokes.isEmpty) return;
    setState(() => _redoStack.add(_strokes.removeLast()));
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    setState(() => _strokes.add(_redoStack.removeLast()));
  }

  Future<void> _exportAndPop() async {
    setState(() => _saving = true);
    try {
      final boundary = _boundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) {
        Navigator.of(context).pop(widget.imagePath);
        return;
      }
      final ui.Image fullImage = await boundary.toImage(pixelRatio: 2.0);
      Uint8List bytes;
      if (_cropRect != null && _cropRect!.width > 20 && _cropRect!.height > 20) {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        final src = Rect.fromLTWH(
          _cropRect!.left * 2,
          _cropRect!.top * 2,
          _cropRect!.width * 2,
          _cropRect!.height * 2,
        );
        final dst = Rect.fromLTWH(0, 0, src.width, src.height);
        canvas.drawImageRect(fullImage, src, dst, Paint());
        final cropped = await recorder
            .endRecording()
            .toImage(src.width.toInt(), src.height.toInt());
        final data = await cropped.toByteData(format: ui.ImageByteFormat.png);
        bytes = data!.buffer.asUint8List();
      } else {
        final data = await fullImage.toByteData(format: ui.ImageByteFormat.png);
        bytes = data!.buffer.asUint8List();
      }
      final savedPath = await widget.screenshotService.saveAnnotatedBytes(
        bytes,
        incognito: widget.incognito,
      );
      if (mounted) Navigator.of(context).pop(savedPath);
    } catch (_) {
      if (mounted) Navigator.of(context).pop(widget.imagePath);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.oledBlack,
      appBar: AppBar(
        title: Text(l10n.tr('screenshot_editor')),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.tr('undo'),
            icon: const Icon(Icons.undo_rounded),
            onPressed: _strokes.isEmpty ? null : _undo,
          ),
          IconButton(
            tooltip: l10n.tr('redo'),
            icon: const Icon(Icons.redo_rounded),
            onPressed: _redoStack.isEmpty ? null : _redo,
          ),
          const SizedBox(width: 4),
          FilledButton.icon(
            onPressed: _saving ? null : _exportAndPop,
            icon: const Icon(Icons.check_rounded, size: 18),
            label: Text(l10n.tr('save')),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: <Widget>[
          if (widget.incognito)
            Container(
              width: double.infinity,
              color: const Color(0xFF1E1A00),
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
              child: Text(
                l10n.tr('incognito_shot'),
                style: const TextStyle(color: Color(0xFFFFD54F), fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ),
          Expanded(
            child: Center(
              child: RepaintBoundary(
                key: _boundaryKey,
                child: GestureDetector(
                  onPanStart: _onPanStart,
                  onPanUpdate: _onPanUpdate,
                  onPanEnd: _onPanEnd,
                  child: Stack(
                    fit: StackFit.loose,
                    children: <Widget>[
                      Image.file(File(widget.imagePath), fit: BoxFit.contain),
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _AnnotationPainter(
                            strokes: _strokes,
                            current: _current,
                            cropRect: _cropRect,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Bottom minimalist tool bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: const BoxDecoration(
              color: AppColors.oledSurface,
              border: Border(top: BorderSide(color: AppColors.subtleBorder)),
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                _ToolChip(
                  icon: Icons.north_east_rounded,
                  label: l10n.tr('tool_arrow'),
                  selected: _tool == AnnotationTool.arrow,
                  onTap: () => setState(() => _tool = AnnotationTool.arrow),
                ),
                _ToolChip(
                  icon: Icons.brush_rounded,
                  label: l10n.tr('tool_highlight'),
                  selected: _tool == AnnotationTool.highlight,
                  onTap: () => setState(() => _tool = AnnotationTool.highlight),
                ),
                _ToolChip(
                  icon: Icons.blur_on_rounded,
                  label: l10n.tr('tool_blur'),
                  selected: _tool == AnnotationTool.blur,
                  onTap: () => setState(() => _tool = AnnotationTool.blur),
                ),
                _ToolChip(
                  icon: Icons.text_fields_rounded,
                  label: l10n.tr('tool_text'),
                  selected: _tool == AnnotationTool.text,
                  onTap: () => setState(() => _tool = AnnotationTool.text),
                ),
                _ToolChip(
                  icon: Icons.crop_rounded,
                  label: l10n.tr('tool_crop'),
                  selected: _tool == AnnotationTool.crop,
                  onTap: () => setState(() => _tool = AnnotationTool.crop),
                ),
                const SizedBox(width: 8),
                ..._colors.map(
                  (c) => GestureDetector(
                    onTap: () => setState(() => _activeColor = c),
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _activeColor == c ? Colors.white : Colors.white24,
                          width: _activeColor == c ? 2.5 : 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolChip extends StatelessWidget {
  const _ToolChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return ChoiceChip(
      selected: selected,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 15, color: selected ? accent : Colors.white70),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
      onSelected: (_) => onTap(),
    );
  }
}

class _AnnotationPainter extends CustomPainter {
  _AnnotationPainter({
    required this.strokes,
    required this.current,
    required this.cropRect,
  });

  final List<_AnnotationStroke> strokes;
  final _AnnotationStroke? current;
  final Rect? cropRect;

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in strokes) {
      _drawStroke(canvas, s);
    }
    if (current != null) {
      _drawStroke(canvas, current!);
    }
    if (cropRect != null) {
      final border = Paint()
        ..color = const Color(0xFF00BCD4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawRect(cropRect!, border);
    }
  }

  void _drawStroke(Canvas canvas, _AnnotationStroke s) {
    if (s.points.isEmpty) return;
    switch (s.tool) {
      case AnnotationTool.highlight:
        if (s.points.length < 2) return;
        final p = Paint()
          ..color = s.color.withValues(alpha: 0.45)
          ..strokeWidth = 14
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke;
        final path = Path()..moveTo(s.points.first.dx, s.points.first.dy);
        for (final pt in s.points.skip(1)) {
          path.lineTo(pt.dx, pt.dy);
        }
        canvas.drawPath(path, p);
        break;
      case AnnotationTool.arrow:
        if (s.points.length < 2) return;
        final start = s.points[0];
        final end = s.points[1];
        final paint = Paint()
          ..color = s.color
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(start, end, paint);
        final angle = math.atan2(end.dy - start.dy, end.dx - start.dx);
        const head = 14.0;
        canvas.drawLine(
          end,
          Offset(end.dx - head * math.cos(angle - 0.5),
              end.dy - head * math.sin(angle - 0.5)),
          paint,
        );
        canvas.drawLine(
          end,
          Offset(end.dx - head * math.cos(angle + 0.5),
              end.dy - head * math.sin(angle + 0.5)),
          paint,
        );
        break;
      case AnnotationTool.blur:
        if (s.points.length < 2) return;
        final rect = Rect.fromPoints(s.points[0], s.points[1]);
        final fill = Paint()..color = Colors.black.withValues(alpha: 0.88);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(6)),
          fill,
        );
        break;
      case AnnotationTool.text:
        if (s.text == null || s.text!.isEmpty) return;
        final tp = TextPainter(
          text: TextSpan(
            text: s.text,
            style: TextStyle(
              color: s.color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              shadows: const <Shadow>[
                Shadow(color: Colors.black, blurRadius: 4),
              ],
            ),
          ),
          textDirection: TextDirection.rtl,
        )..layout();
        tp.paint(canvas, s.points.first);
        break;
      case AnnotationTool.crop:
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _AnnotationPainter oldDelegate) => true;
}
