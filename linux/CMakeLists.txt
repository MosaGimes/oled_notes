cmake_minimum_required(VERSION 3.10)
project(runner LANGUAGES CXX)

set(BINARY_NAME "oled_notes")
set(APPLICATION_ID "com.example.oled_notes")

cmake_policy(SET CMP0063 NEW)

# Flutter desktop plugins (window_manager, tray_manager, hotkey_manager, screen_capturer)
# are wired automatically via flutter/generated_plugins.cmake after running `flutter pub get`.
include(flutter/generated_plugins.cmake OPTIONAL)
