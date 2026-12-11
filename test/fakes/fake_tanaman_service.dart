import 'package:floradex_3001/models/model_tanaman.dart';
import 'package:floradex_3001/services/tanaman_service.dart';

// Service palsu untuk pengujian. Data dikembalikan langsung dari memori,
// jadi test tidak memakai jaringan dan tidak butuh API key.
class FakeTanamanService implements TanamanService {
  FakeTanamanService({
    this.daftar = const [],
    this.error,
  });

  final List<Tanaman> daftar;
  final Exception? error;

  int jumlahPanggilan = 0;

  @override
  Future<List<Tanaman>> fetchTanaman({int page = 32}) async {
    jumlahPanggilan++;

    if (error != null) throw error!;

    return daftar;
  }

  @override
  Future<Tanaman> fetchDetailTanaman(Tanaman tanaman) async {
    if (error != null) throw error!;

    return tanaman;
  }

  @override
  void close() {}
}
