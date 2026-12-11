// Unit test: model Tanaman, model Catatan, dan format tanggal.
import 'package:flutter_test/flutter_test.dart';

import 'package:floradex_3001/models/model_catatan.dart';
import 'package:floradex_3001/models/model_tanaman.dart';
import 'package:floradex_3001/utils/format_tanggal.dart';

void main() {
  group('Tanaman', () {
    test('fromJson membaca data species-list', () {
      final tanaman = Tanaman.fromJson({
        'id': 12,
        'common_name': 'Aloe Vera',
        'scientific_name': ['Aloe vera', 'Aloe barbadensis'],
        'default_image': {'small_url': 'https://contoh.com/aloe.jpg'},
      });

      expect(tanaman.id, '12');
      expect(tanaman.nama, 'Aloe Vera');
      expect(tanaman.namaLatin, 'Aloe vera, Aloe barbadensis');
      expect(tanaman.gambar, 'https://contoh.com/aloe.jpg');
    });

    test('fromJson memberi nilai bawaan bila data kosong', () {
      final tanaman = Tanaman.fromJson({
        'id': 7,
        'default_image': null,
      });

      expect(tanaman.nama, 'Tanpa Nama');
      expect(tanaman.namaLatin, '');
      expect(tanaman.gambar, '');
    });

    test('fromDetailJson menyusun informasi perawatan', () {
      const awal = Tanaman(
        id: '12',
        nama: 'Aloe Vera',
        namaLatin: 'Aloe vera',
      );

      final detail = Tanaman.fromDetailJson({
        'watering': 'Minimum',
        'sunlight': ['full sun', 'part shade'],
        'description': 'Tanaman sukulen.',
      }, awal);

      expect(detail.id, '12');
      expect(
        detail.perawatan,
        'Penyiraman: Minimum\nCahaya matahari: full sun, part shade',
      );
      expect(detail.deskripsi, 'Tanaman sukulen.');
    });
  });

  group('Catatan', () {
    test('toMap lalu fromMap menghasilkan data yang sama', () {
      final catatan = Catatan(
        id: 3,
        userId: 'user-a',
        tanamanId: '12',
        namaTanaman: 'Aloe Vera',
        isi: 'Disiram 200 ml',
        dibuatPada: DateTime(2026, 12, 14, 8, 30),
      );

      final hasil = Catatan.fromMap(catatan.toMap());

      expect(hasil.id, 3);
      expect(hasil.userId, 'user-a');
      expect(hasil.tanamanId, '12');
      expect(hasil.namaTanaman, 'Aloe Vera');
      expect(hasil.isi, 'Disiram 200 ml');
      expect(hasil.dibuatPada, DateTime(2026, 12, 14, 8, 30));
    });

    test('catatan baru tidak mengirim kolom id', () {
      final map = Catatan(
        userId: 'user-a',
        tanamanId: '12',
        namaTanaman: 'Aloe Vera',
        isi: 'Pindah ke pot besar',
        dibuatPada: DateTime(2026, 12, 14),
      ).toMap();

      expect(map.containsKey('id'), isFalse);
      expect(map['user_id'], 'user-a');
    });
  });

  test('formatTanggal menulis tanggal dan jam dua digit', () {
    expect(formatTanggal(DateTime(2026, 3, 5, 7, 4)), '05/03/2026 07.04');
  });
}
