import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:screen_capturer/screen_capturer.dart';
import 'package:uuid/uuid.dart';

/// Captures a screen region on desktop or picks an image fallback on mobile/web.
class ScreenshotService {
  ScreenshotService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;
  final Uuid _uuid = const Uuid();

  bool get isDesktop =>
      !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

  Future<String> _buildOutputPath({required bool incognito}) async {
    final baseDir = incognito
        ? await getTemporaryDirectory()
        : await getApplicationSupportDirectory();
    final folder = Directory(p.join(baseDir.path, 'screenshots'));
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    return p.join(folder.path, 'shot_${_uuid.v4()}.png');
  }

  /// Captures a region on desktop and returns the saved PNG path (or null if canceled).
  Future<String?> captureRegion({required bool incognito}) async {
    final outPath = await _buildOutputPath(incognito: incognito);

    if (isDesktop) {
      try {
        final captured = await ScreenCapturer.instance.capture(
          mode: CaptureMode.region,
          imagePath: outPath,
          copyToClipboard: !incognito,
          silent: true,
        );
        if (captured?.imagePath != null && captured!.imagePath!.isNotEmpty) {
          return captured.imagePath;
        }
        return null;
      } catch (_) {
        // Fallback to image picker if capture permission was denied or unsupported.
      }
    }

    try {
      final picked = await _picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return null;
      final saved = await File(picked.path).copy(outPath);
      return saved.path;
    } catch (_) {
      return null;
    }
  }

  /// Saves annotated PNG bytes into the local vault (or temp dir in incognito mode).
  Future<String> saveAnnotatedBytes(
    Uint8List pngBytes, {
    required bool incognito,
  }) async {
    final outPath = await _buildOutputPath(incognito: incognito);
    final file = File(outPath);
    await file.writeAsBytes(pngBytes, flush: true);
    return file.path;
  }
}
