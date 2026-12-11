import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:floradex_3001/utils/app_colors.dart';

class ProfileProvider extends ChangeNotifier {
  final SharedPreferencesAsync _prefs;

  ProfileProvider(this._prefs);

  String _userId = '';
  String _email = '';
  String _displayName = 'Pengguna';
  int _colorIndex = 0;

  String get displayName => _displayName;
  String get email => _email;
  int get colorIndex => _colorIndex;

  Color get avatarColor =>
      AppColors.avatarColors[_colorIndex];

  String get initial {
    final name = _displayName.trim();

    if (name.isEmpty) return '?';

    return name[0].toUpperCase();
  }

  // Memuat profil sesuai akun yang sedang login.
  Future<void> loadForUser(
    String uid,
    String email,
  ) async {
    _userId = uid;
    _email = email;

    _displayName = await _prefs.getString(
          'profile_name_$uid',
        ) ??
        _defaultName(email);

    _colorIndex = await _prefs.getInt(
          'profile_color_$uid',
        ) ??
        0;

    if (_colorIndex < 0 ||
        _colorIndex >= AppColors.avatarColors.length) {
      _colorIndex = 0;
    }

    notifyListeners();
  }

  String _defaultName(String email) {
    if (email.isEmpty) return 'Pengguna';

    return email.split('@').first;
  }

  Future<void> updateName(String name) async {
    if (_userId.isEmpty) return;

    final value = name.trim();

    if (value.isEmpty) return;

    _displayName = value;

    await _prefs.setString(
      'profile_name_$_userId',
      value,
    );

    notifyListeners();
  }

  Future<void> updateColor(int index) async {
    if (_userId.isEmpty) return;

    if (index < 0 ||
        index >= AppColors.avatarColors.length) {
      return;
    }

    _colorIndex = index;

    await _prefs.setInt(
      'profile_color_$_userId',
      index,
    );

    notifyListeners();
  }
}