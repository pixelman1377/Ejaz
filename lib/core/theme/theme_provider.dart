import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  /// رنگ‌های پیشنهادی پوسته. عضو اول همان سبز پیش‌فرض است؛
  /// بقیه فقط رنگ تأکیدی (primary) را عوض می‌کنند.
  static const List<Color> palette = [
    Color(0xFF3FA375),
    Color(0xFF7C2D12),
    Color(0xFF1E3A8A),
    Color(0xFF14532D),
    Color(0xFF581C87),
    Color(0xFF7F1D1D),
    Color(0xFF0F766E),
    Color(0xFFB45309),
  ];

  static const String _kSeedIndex = 'settings_seed_index';
  static const String _kFont = 'settings_font';
  static const String _kScale = 'settings_text_scale';
  static const String _kHeight = 'settings_line_height';
  static const String _kThemeMode = 'settings_theme_mode';
  static const String _kProgressPrefix = 'progress_';

  int _seedIndex = 0;
  String _fontKey = 'vazirmatn';
  double _textScale = 1.0;
  double _lineHeight = 1.9;
  ThemeMode _themeMode = ThemeMode.system;
  final Map<String, double> _progress = {};

  int get seedIndex => _seedIndex;
  Color get seedColor => palette[_seedIndex];
  String get fontKey => _fontKey;
  double get textScale => _textScale;
  double get lineHeight => _lineHeight;
  ThemeMode get themeMode => _themeMode;

  double progressOf(String storyId) => _progress[storyId] ?? 0;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    _seedIndex = (prefs.getInt(_kSeedIndex) ?? 0).clamp(0, palette.length - 1);
    _fontKey = prefs.getString(_kFont) ?? 'vazirmatn';
    _textScale = prefs.getDouble(_kScale) ?? 1.0;
    _lineHeight = prefs.getDouble(_kHeight) ?? 1.9;

    final modeIndex = prefs.getInt(_kThemeMode) ?? 0;
    _themeMode = ThemeMode.values[modeIndex.clamp(0, 2)];

    for (final key in prefs.getKeys()) {
      if (key.startsWith(_kProgressPrefix)) {
        final id = key.substring(_kProgressPrefix.length);
        final value = prefs.getDouble(key);
        if (value != null) _progress[id] = value;
      }
    }

    notifyListeners();
  }

  Future<void> setSeedIndex(int index) async {
    if (index == _seedIndex) return;
    _seedIndex = index.clamp(0, palette.length - 1);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kSeedIndex, _seedIndex);
  }

  Future<void> setFont(String key) async {
    if (key == _fontKey) return;
    _fontKey = key;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kFont, _fontKey);
  }

  Future<void> setTextScale(double value) async {
    _textScale = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kScale, _textScale);
  }

  Future<void> setLineHeight(double value) async {
    _lineHeight = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kHeight, _lineHeight);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kThemeMode, mode.index);
  }

  /// نسبت پیشرفت مطالعه را ذخیره می‌کند. notifyListeners لازم است تا
  /// نوار پیشرفت در صفحهٔ خانه بعد از برگشت از خواننده تازه شود.
  Future<void> saveProgress(String storyId, double ratio) async {
    final value = ratio.clamp(0.0, 1.0);
    _progress[storyId] = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('$_kProgressPrefix$storyId', value);
  }
}