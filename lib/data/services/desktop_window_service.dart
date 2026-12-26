import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

/// Manages desktop frameless OLED window, sticky always-on-top mode, system tray,
/// and global hotkeys. Safely no-ops on mobile and web.
class DesktopWindowService with WindowListener, TrayListener {
  DesktopWindowService._();
  static final DesktopWindowService instance = DesktopWindowService._();

  bool get isDesktop =>
      !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

  VoidCallback? onGlobalNewNote;
  VoidCallback? onGlobalScreenshot;
  bool minimizeToTray = true;

  Future<void> init({
    required VoidCallback onNewNote,
    required VoidCallback onScreenshot,
    bool startMinimizedToTray = true,
  }) async {
    if (!isDesktop) return;

    onGlobalNewNote = onNewNote;
    onGlobalScreenshot = onScreenshot;
    minimizeToTray = startMinimizedToTray;

    await windowManager.ensureInitialized();
    const options = WindowOptions(
      size: Size(430, 720),
      minimumSize: Size(340, 480),
      center: true,
      backgroundColor: Colors.black,
      skipTaskbar: false,
      titleBarStyle: TitleBarStyle.hidden,
      title: 'Notes',
    );
    await windowManager.waitUntilReadyToShow(options, () async {
      await windowManager.show();
      await windowManager.focus();
    });

    windowManager.addListener(this);
    await windowManager.setPreventClose(true);

    await _registerHotkeys();
    await _initTray();
  }

  Future<void> _registerHotkeys() async {
    try {
      await hotKeyManager.unregisterAll();

      final newNoteHotKey = HotKey(
        key: PhysicalKeyboardKey.keyN,
        modifiers: const <HotKeyModifier>[HotKeyModifier.control],
        scope: HotKeyScope.system,
      );
      await hotKeyManager.register(
        newNoteHotKey,
        keyDownHandler: (_) => onGlobalNewNote?.call(),
      );

      final shotHotKey = HotKey(
        key: PhysicalKeyboardKey.keyS,
        modifiers: const <HotKeyModifier>[
          HotKeyModifier.control,
          HotKeyModifier.shift,
        ],
        scope: HotKeyScope.system,
      );
      await hotKeyManager.register(
        shotHotKey,
        keyDownHandler: (_) => onGlobalScreenshot?.call(),
      );
    } catch (_) {
      // Ignore if OS denies global hotkey registration.
    }
  }

  Future<void> _initTray() async {
    try {
      trayManager.addListener(this);
      await trayManager.setToolTip('OLED Notes');
      await trayManager.setContextMenu(
        Menu(
          items: <MenuItem>[
            MenuItem(key: 'show', label: 'Show Notes'),
            MenuItem(key: 'new_note', label: 'New Note (+ ملاحظة)'),
            MenuItem(key: 'screenshot', label: 'Screenshot (لقطة شاشة)'),
            MenuItem.separator(),
            MenuItem(key: 'quit', label: 'Quit'),
          ],
        ),
      );
    } catch (_) {
      // Optional tray icon setup.
    }
  }

  Future<void> startDrag() async {
    if (!isDesktop) return;
    await windowManager.startDragging();
  }

  Future<void> minimize() async {
    if (!isDesktop) return;
    await windowManager.minimize();
  }

  Future<void> closeOrHide() async {
    if (!isDesktop) return;
    if (minimizeToTray) {
      await windowManager.hide();
    } else {
      await windowManager.destroy();
    }
  }

  Future<void> enterStickyMode({double opacity = 0.92}) async {
    if (!isDesktop) return;
    await windowManager.setAlwaysOnTop(true);
    await windowManager.setSize(const Size(300, 320));
    await windowManager.setOpacity(opacity);
  }

  Future<void> exitStickyMode() async {
    if (!isDesktop) return;
    await windowManager.setOpacity(1.0);
    await windowManager.setAlwaysOnTop(false);
    await windowManager.setSize(const Size(430, 720));
  }

  Future<void> setOpacity(double value) async {
    if (!isDesktop) return;
    await windowManager.setOpacity(value.clamp(0.35, 1.0));
  }

  @override
  void onWindowClose() {
    closeOrHide();
  }

  @override
  void onTrayIconMouseDown() {
    windowManager.show();
    windowManager.focus();
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case 'show':
        windowManager.show();
        windowManager.focus();
        break;
      case 'new_note':
        windowManager.show();
        windowManager.focus();
        onGlobalNewNote?.call();
        break;
      case 'screenshot':
        onGlobalScreenshot?.call();
        break;
      case 'quit':
        windowManager.destroy();
        break;
    }
  }
}
