import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:floradex_3001/models/model_tanaman.dart';

class FavoriteProvider extends ChangeNotifier {
  final SharedPreferencesAsync _prefs;

  FavoriteProvider(this._prefs);

  String _userId = '';

  List<Tanaman> _favorites = [];

  List<Tanaman> get favorites =>
      List.unmodifiable(_favorites);

  int get jumlahFavorit => _favorites.length;

  bool isFavorite(String id) {
    return _favorites.any((item) => item.id == id);
  }

  // Memuat daftar favorit sesuai pengguna.
  Future<void> loadForUser(String uid) async {
    _userId = uid;

    try {
      final raw = await _prefs.getString(
        'favorites_$uid',
      );

      if (raw == null || raw.isEmpty) {
        _favorites = [];
      } else {
        final List data = jsonDecode(raw);

        _favorites = data.map((item) {
          final map = Map<String, dynamic>.from(item);

          return Tanaman(
            id: map['id']?.toString() ?? '',
            nama: map['nama']?.toString() ?? '',
            namaLatin: map['namaLatin']?.toString() ?? '',
            gambar: map['gambar']?.toString() ?? '',
            perawatan: map['perawatan']?.toString() ?? '',
            deskripsi: map['deskripsi']?.toString() ?? '',
          );
        }).toList();
      }
    } catch (_) {
      _favorites = [];
    }

    notifyListeners();
  }

  // Menambahkan atau menghapus favorit.
  Future<void> toggleFavorite(Tanaman tanaman) async {
    if (isFavorite(tanaman.id)) {
      _favorites.removeWhere(
        (item) => item.id == tanaman.id,
      );
    } else {
      _favorites.add(tanaman);
    }

    notifyListeners();

    await _save();
  }

  Future<void> removeFavorite(String id) async {
    _favorites.removeWhere(
      (item) => item.id == id,
    );

    notifyListeners();

    await _save();
  }

  Future<void> clearFavorites() async {
    _favorites.clear();

    notifyListeners();

    await _save();
  }

  Future<void> _save() async {
    if (_userId.isEmpty) return;

    final data = _favorites.map((item) {
      return {
        'id': item.id,
        'nama': item.nama,
        'namaLatin': item.namaLatin,
        'gambar': item.gambar,
        'perawatan': item.perawatan,
        'deskripsi': item.deskripsi,
      };
    }).toList();

    await _prefs.setString(
      'favorites_$_userId',
      jsonEncode(data),
    );
  }
}