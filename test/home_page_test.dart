// Widget test: HomePage memakai FakeTanamanService, bukan jaringan asli.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:floradex_3001/models/model_tanaman.dart';
import 'package:floradex_3001/pages/home_page.dart';
import 'package:floradex_3001/providers/favorite_provider.dart';

import 'fakes/fake_tanaman_service.dart';

void main() {
  const daftarUji = [
    Tanaman(id: '1', nama: 'Aloe Vera', namaLatin: 'Aloe vera'),
    Tanaman(id: '2', nama: 'Monstera', namaLatin: 'Monstera deliciosa'),
  ];

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  Widget buatApp(FakeTanamanService service) {
    return ChangeNotifierProvider(
      create: (_) => FavoriteProvider(SharedPreferencesAsync()),
      child: MaterialApp(
        home: HomePage(service: service),
      ),
    );
  }

  testWidgets('menampilkan daftar tanaman dari service palsu', (tester) async {
    final service = FakeTanamanService(daftar: daftarUji);

    await tester.pumpWidget(buatApp(service));
    await tester.pumpAndSettle();

    expect(service.jumlahPanggilan, 1);
    expect(find.text('Aloe Vera'), findsOneWidget);
    expect(find.text('Monstera'), findsOneWidget);
  });

  testWidgets('tombol hati menandai tanaman sebagai favorit', (tester) async {
    await tester.pumpWidget(buatApp(FakeTanamanService(daftar: daftarUji)));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.favorite), findsNothing);

    await tester.tap(find.byTooltip('Tambahkan ke favorit').first);
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.byTooltip('Hapus dari favorit'), findsOneWidget);
    // Angka pada badge ikon favorit di AppBar.
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('menampilkan pesan error dan bisa mencoba lagi', (tester) async {
    final service = FakeTanamanService(
      error: Exception('Server sedang gangguan'),
    );

    await tester.pumpWidget(buatApp(service));
    await tester.pumpAndSettle();

    expect(find.text('Tanaman tidak dapat dimuat.'), findsOneWidget);

    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();

    expect(service.jumlahPanggilan, 2);
  });
}
