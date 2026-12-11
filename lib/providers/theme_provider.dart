
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  final SharedPreferencesAsync _prefs;

  bool _isDark;

  ThemeProvider(
    this._prefs, {
    required bool initialIsDark,
  }) : _isDark = initialIsDark;

  bool get isDark => _isDark;

  ThemeMode get themeMode =>
      _isDark ? ThemeMode.dark : ThemeMode.light;

  // Tema terang.
  ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: 'Poppins',
      colorSchemeSeed: Colors.green,
    );
  }

  // Tema gelap.
  ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: 'Poppins',
      colorSchemeSeed: Colors.green,
    );
  }

  // Mengubah tema dan menyimpan pilihannya.
  Future<void> toggleTheme() async {
    _isDark = !_isDark;

    await _prefs.setBool('theme_dark', _isDark);

    notifyListeners();
  }
}
