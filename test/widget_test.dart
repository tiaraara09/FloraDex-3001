// Widget test: kartu TanamanTile.
// File ini menggantikan widget_test.dart bawaan Flutter (tes counter).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:floradex_3001/models/model_tanaman.dart';
import 'package:floradex_3001/widgets/tanaman_tile.dart';

void main() {
  const aloe = Tanaman(id: '1', nama: 'Aloe Vera', namaLatin: 'Aloe vera');

  Widget bungkus(Widget child) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(width: 200, height: 280, child: child),
        ),
      ),
    );
  }

  testWidgets('menampilkan nama dan menjalankan callback', (tester) async {
    var jumlahBuka = 0;
    var jumlahFavorit = 0;

    await tester.pumpWidget(bungkus(
      TanamanTile(
        tanaman: aloe,
        isFavorite: false,
        onTap: () => jumlahBuka++,
        onFavoriteTap: () => jumlahFavorit++,
      ),
    ));

    expect(find.text('Aloe Vera'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);

    await tester.tap(find.byTooltip('Tambahkan ke favorit'));
    await tester.tap(find.text('Aloe Vera'));

    expect(jumlahFavorit, 1);
    expect(jumlahBuka, 1);
  });

  testWidgets('ikon hati penuh saat sudah favorit', (tester) async {
    await tester.pumpWidget(bungkus(
      TanamanTile(
        tanaman: aloe,
        isFavorite: true,
        onTap: () {},
        onFavoriteTap: () {},
      ),
    ));

    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.byTooltip('Hapus dari favorit'), findsOneWidget);
  });
}
