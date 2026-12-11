// Unit test: favorit disimpan di SharedPreferences.
// Penyimpanan diganti versi memori agar test tidak butuh perangkat.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:floradex_3001/models/model_tanaman.dart';
import 'package:floradex_3001/providers/favorite_provider.dart';

void main() {
  const aloe = Tanaman(id: '1', nama: 'Aloe Vera', namaLatin: 'Aloe vera');

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('favorit tetap ada setelah provider dibuat ulang', () async {
    final pertama = FavoriteProvider(SharedPreferencesAsync());
    await pertama.loadForUser('user-a');
    await pertama.toggleFavorite(aloe);

    // Meniru aplikasi yang ditutup lalu dibuka lagi.
    final kedua = FavoriteProvider(SharedPreferencesAsync());
    await kedua.loadForUser('user-a');

    expect(kedua.isFavorite('1'), isTrue);
    expect(kedua.favorites.single.nama, 'Aloe Vera');
  });

  test('menekan favorit dua kali menghapusnya lagi', () async {
    final provider = FavoriteProvider(SharedPreferencesAsync());
    await provider.loadForUser('user-a');

    await provider.toggleFavorite(aloe);
    await provider.toggleFavorite(aloe);

    expect(provider.isFavorite('1'), isFalse);
    expect(provider.jumlahFavorit, 0);
  });

  test('favorit tiap akun disimpan terpisah', () async {
    final provider = FavoriteProvider(SharedPreferencesAsync());
    await provider.loadForUser('user-a');
    await provider.toggleFavorite(aloe);

    await provider.loadForUser('user-b');

    expect(provider.jumlahFavorit, 0);
  });
}
