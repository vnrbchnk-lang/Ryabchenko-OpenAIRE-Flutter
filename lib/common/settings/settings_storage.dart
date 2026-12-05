import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsStorage {
  SettingsStorage(this._prefs);

  final SharedPreferencesWithCache? _prefs;

  static const String _themeModeKey = 'theme_mode';
  static const String _localeKey = 'locale';

  static const Set<String> keys = {_themeModeKey, _localeKey};

  static Future<SettingsStorage> create() async {
    try {
      final prefs = await SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(allowList: keys),
      );
      return SettingsStorage(prefs);
    } on Object {
      return SettingsStorage(null);
    }
  }

  ThemeMode get themeMode {
    try {
      return switch (_prefs?.getString(_themeModeKey)) {
        'dark' => ThemeMode.dark,
        _ => ThemeMode.light,
      };
    } on TypeError {
      return ThemeMode.light;
    }
  }

  Locale get locale {
    try {
      return switch (_prefs?.getString(_localeKey)) {
        'en' => const Locale('en'),
        _ => const Locale('ru'),
      };
    } on TypeError {
      return const Locale('ru');
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final prefs = _prefs;
    if (prefs == null) return;
    try {
      await prefs.setString(_themeModeKey, mode.name);
    } on Object {
      return;
    }
  }

  Future<void> setLocale(Locale locale) async {
    final prefs = _prefs;
    if (prefs == null) return;
    try {
      await prefs.setString(_localeKey, locale.languageCode);
    } on Object {
      return;
    }
  }
}
