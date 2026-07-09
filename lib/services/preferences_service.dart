import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const String _keyDarkMode = 'is_dark_mode';
  static const String _keyGridView = 'is_grid_view';
  static const String _keySortOrder = 'sort_order';
  static const String _keyFontSize = 'font_size';

  static final PreferencesService instance = PreferencesService._init();
  PreferencesService._init();

  Future<bool> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyDarkMode) ?? false; // Default: Light Mode
  }

  Future<void> setThemeMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarkMode, isDark);
  }

  Future<bool> getViewMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyGridView) ?? true; // Default: Grid View
  }

  Future<void> setViewMode(bool isGrid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyGridView, isGrid);
  }

  Future<String> getSortOrder() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keySortOrder) ?? 'recent'; // 'recent', 'oldest', 'az', 'za'
  }

  Future<void> setSortOrder(String order) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySortOrder, order);
  }

  Future<String> getFontSize() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyFontSize) ?? 'medium'; // 'small', 'medium', 'large'
  }

  Future<void> setFontSize(String size) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyFontSize, size);
  }
}
