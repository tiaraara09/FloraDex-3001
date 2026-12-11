import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floradex_3001/models/model_catatan.dart';
import 'package:floradex_3001/models/model_tanaman.dart';
import 'package:floradex_3001/providers/auth_provider.dart';
import 'package:floradex_3001/services/database_helper.dart';
import 'package:floradex_3001/widgets/catatan_section.dart';
import 'package:floradex_3001/pages/tanaman_detail_page.dart';

// Menampilkan semua catatan perawatan milik pengguna dari SQLite.
class CatatanPage extends StatefulWidget {
  const CatatanPage({super.key});

  @override
  State<CatatanPage> createState() => _CatatanPageState();
}

class _CatatanPageState extends State<CatatanPage> {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Catatan> _catatan = [];
  bool _loading = true;

  String get _userId => context.read<AuthProvider>().user?.uid ?? '';

  @override
  void initState() {
    super.initState();
    _muatCatatan();
  }

  Future<void> _muatCatatan() async {
    final hasil = await _db.ambilCatatan(userId: _userId);

    if (!mounted) return;

    setState(() {
      _catatan = hasil;
      _loading = false;
    });
  }

  Future<void> _hapusCatatan(int index) async {
    final catatan = _catatan[index];

    setState(() => _catatan.removeAt(index));

    if (catatan.id != null) {
      await _db.hapusCatatan(catatan.id!);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Catatan dihapus.')),
    );
  }

  Future<void> _bukaTanaman(Catatan catatan) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TanamanDetailPage(
          tanaman: Tanaman(
            id: catatan.tanamanId,
            nama: catatan.namaTanaman,
            namaLatin: '',
          ),
        ),
      ),
    );

    // Catatan bisa bertambah atau berkurang di halaman detail.
    await _muatCatatan();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Catatan Saya (${_catatan.length})'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _catatan.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Belum ada catatan.\n'
                      'Buka detail tanaman lalu tekan Tambah.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _catatan.length,
                  itemBuilder: (context, index) {
                    final catatan = _catatan[index];

                    return CatatanItem(
                      key: ValueKey(catatan.id),
                      catatan: catatan,
                      tampilkanNamaTanaman: true,
                      onDismissed: () => _hapusCatatan(index),
                      onTap: () => _bukaTanaman(catatan),
                    );
                  },
                ),
    );
  }
}
