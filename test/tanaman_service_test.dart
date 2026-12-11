// Unit test: TanamanService memakai MockClient, bukan jaringan asli.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:floradex_3001/services/tanaman_service.dart';

void main() {
  test('fetchTanaman mengubah JSON menjadi daftar Tanaman', () async {
    late Uri urlDipanggil;

    final client = MockClient((request) async {
      urlDipanggil = request.url;

      return http.Response(
        jsonEncode({
          'data': [
            {'id': 1, 'common_name': 'Aloe Vera', 'scientific_name': ['Aloe vera']},
            {'id': 2, 'common_name': 'Monstera', 'scientific_name': ['Monstera deliciosa']},
          ],
        }),
        200,
      );
    });

    final service = TanamanService(client: client, apiKey: 'kunci-uji');
    final hasil = await service.fetchTanaman(page: 3);

    expect(hasil.length, 2);
    expect(hasil.first.nama, 'Aloe Vera');
    expect(hasil.last.namaLatin, 'Monstera deliciosa');
    expect(urlDipanggil.path, '/api/v2/species-list');
    expect(urlDipanggil.queryParameters['key'], 'kunci-uji');
    expect(urlDipanggil.queryParameters['page'], '3');
  });

  test('status selain 200 menghasilkan Exception', () async {
    final client = MockClient((_) async => http.Response('error', 500));
    final service = TanamanService(client: client, apiKey: 'kunci-uji');

    await expectLater(
      service.fetchTanaman(),
      throwsA(isA<Exception>()),
    );
  });

  test('API key kosong ditolak sebelum request dikirim', () async {
    var jumlahRequest = 0;

    final client = MockClient((_) async {
      jumlahRequest++;
      return http.Response('{}', 200);
    });

    final service = TanamanService(client: client, apiKey: '');

    await expectLater(
      service.fetchTanaman(),
      throwsA(isA<Exception>()),
    );
    expect(jumlahRequest, 0);
  });
}
