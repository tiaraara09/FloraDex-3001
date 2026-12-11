import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:floradex_3001/models/model_tanaman.dart';

class TanamanService {
  // client dan apiKey bisa diganti saat pengujian,
  // sehingga test tidak memakai jaringan asli.
  TanamanService({http.Client? client, String? apiKey})
      : _client = client ?? http.Client(),
        _apiKey = apiKey ?? _apiKeyDariBuild;

  final http.Client _client;
  final String _apiKey;

  // Diisi lewat --dart-define-from-file=env.json saat run atau build.
  static const String _apiKeyDariBuild =
      String.fromEnvironment('PERENUAL_API_KEY');

  static const String _host = 'perenual.com';

  // Mengambil daftar tanaman
  Future<List<Tanaman>> fetchTanaman({int page = 32}) async {
    _checkApiKey();

    final uri = Uri.https(
      _host,
      '/api/v2/species-list',
      {
        'key': _apiKey,
        'page': '$page',
      },
    );

    final response = await _client.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mengambil tanaman: ${response.statusCode}',
      );
    }

    final hasil = jsonDecode(response.body);
    final List data = hasil['data'] ?? [];

    return data
        .map((item) => Tanaman.fromJson(item))
        .toList();
  }

  // Mengambil detail satu tanaman
  Future<Tanaman> fetchDetailTanaman(Tanaman tanaman) async {
    _checkApiKey();

    final uri = Uri.https(
      _host,
      '/api/v2/species/details/${tanaman.id}',
      {
        'key': _apiKey,
      },
    );

    final response = await _client.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mengambil detail tanaman: ${response.statusCode}',
      );
    }

    final data = jsonDecode(response.body);

    return Tanaman.fromDetailJson(data, tanaman);
  }

  void _checkApiKey() {
    if (_apiKey.isEmpty) {
      throw Exception('API Key belum diatur.');
    }
  }

  void close() {
    _client.close();
  }
}
