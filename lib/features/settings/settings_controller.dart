import 'package:flutter/material.dart';

import '../../data/key_value_store.dart';

/// Theme override and the hide-balance choice, remembered between launches.
class SettingsController extends ChangeNotifier {
  SettingsController(this._store);

  final KeyValueStore _store;

  static const _themeKey = 'settings.theme_mode';
  static const _hideBalanceKey = 'settings.hide_balance';

  ThemeMode _themeMode = ThemeMode.system;
  bool _hideBalance = false;

  ThemeMode get themeMode => _themeMode;
  bool get hideBalance => _hideBalance;

  /// Called once before the first frame, so the saved theme shows straight
  /// away with no light-to-dark flash.
  Future<void> restore() async {
    final theme = await _store.read(_themeKey);
    final hide = await _store.read(_hideBalanceKey);
    _themeMode = ThemeMode.values.firstWhere((m) => m.name == theme, orElse: () => ThemeMode.system);
    _hideBalance = hide == 'true';
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners();
    await _store.write(_themeKey, mode.name);
  }

  Future<void> toggleHideBalance() async {
    _hideBalance = !_hideBalance;
    notifyListeners();
    await _store.write(_hideBalanceKey, '$_hideBalance');
  }
}
