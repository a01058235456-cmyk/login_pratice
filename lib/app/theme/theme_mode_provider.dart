import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final _themeStorageProvider = Provider((ref) => const FlutterSecureStorage());

final themeModeProvider =
StateNotifierProvider<ThemeModeController, ThemeMode>((ref) {
  final storage = ref.watch(_themeStorageProvider);
  return ThemeModeController(storage);
});

class ThemeModeController extends StateNotifier<ThemeMode> {
  static const _key = 'theme_mode'; // system | light | dark
  final FlutterSecureStorage storage;

  ThemeModeController(this.storage) : super(ThemeMode.system) {
    _load();
  }

  Future<void> _load() async {
    final v = await storage.read(key: _key);
    if (v == 'light') state = ThemeMode.light;
    if (v == 'dark') state = ThemeMode.dark;
    if (v == 'system') state = ThemeMode.system;
  }

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    final v = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await storage.write(key: _key, value: v);
  }
}
