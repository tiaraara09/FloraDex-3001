import 'package:flutter/material.dart';

import 'package:floradex_3001/models/model_catatan.dart';
import 'package:floradex_3001/models/model_tanaman.dart';
import 'package:floradex_3001/services/database_helper.dart';
import 'package:floradex_3001/utils/format_tanggal.dart';

// Bagian "Catatan Perawatan Saya" di halaman detail tanaman.
// Catatan disimpan di SQLite, jadi tetap ada setelah aplikasi ditutup.
class CatatanSection extends StatefulWidget {
  final Tanaman tanaman;
  final String userId;

  const CatatanSection({
    super.key,
    required this.tanaman,
    required this.userId,
  });

  @override
  State<CatatanSection> createState() => _CatatanSectionState();
}

class _CatatanSectionState extends State<CatatanSection> {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Catatan> _catatan = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _muatCatatan();
  }

  Future<void> _muatCatatan() async {
    final hasil = await _db.ambilCatatan(
      userId: widget.userId,
      tanamanId: widget.tanaman.id,
    );

    if (!mounted) return;

    setState(() {
      _catatan = hasil;
      _loading = false;
    });
  }

  Future<void> _tambahCatatan() async {
    final isi = await showDialog<String>(
      context: context,
      builder: (_) => const TambahCatatanDialog(),
    );

    if (isi == null || isi.trim().isEmpty) return;

    await _db.tambahCatatan(
      Catatan(
        userId: widget.userId,
        tanamanId: widget.tanaman.id,
        namaTanaman: widget.tanaman.nama,
        isi: isi.trim(),
        dibuatPada: DateTime.now(),
      ),
    );

    await _muatCatatan();
  }

  Future<void> _hapusCatatan(int index) async {
    final catatan = _catatan[index];

    // Item dihapus dari daftar lebih dulu agar Dismissible tidak error.
    setState(() => _catatan.removeAt(index));

    if (catatan.id != null) {
      await _db.hapusCatatan(catatan.id!);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Catatan dihapus.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Catatan Perawatan Saya',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: _tambahCatatan,
              icon: const Icon(Icons.add),
              label: const Text('Tambah'),
            ),
          ],
        ),

        const SizedBox(height: 6),

        if (_loading)
          const LinearProgressIndicator()
        else if (_catatan.isEmpty)
          const Text(
            'Belum ada catatan. Tekan Tambah untuk mencatat perawatan.',
          )
        else ...[
          const Text(
            'Geser catatan ke kiri untuk menghapus.',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < _catatan.length; i++)
            CatatanItem(
              key: ValueKey(_catatan[i].id),
              catatan: _catatan[i],
              onDismissed: () => _hapusCatatan(i),
            ),
        ],

        const SizedBox(height: 22),
      ],
    );
  }
}

// Satu kartu catatan yang bisa digeser ke kiri untuk dihapus.
class CatatanItem extends StatelessWidget {
  final Catatan catatan;
  final VoidCallback onDismissed;
  final bool tampilkanNamaTanaman;
  final VoidCallback? onTap;

  const CatatanItem({
    super.key,
    required this.catatan,
    required this.onDismissed,
    this.tampilkanNamaTanaman = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tanggal = formatTanggal(catatan.dibuatPada);

    return Dismissible(
      key: ValueKey('catatan-${catatan.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismissed(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: ListTile(
          leading: const Icon(Icons.edit_note),
          title: Text(catatan.isi),
          subtitle: Text(
            tampilkanNamaTanaman
                ? '${catatan.namaTanaman} • $tanggal'
                : tanggal,
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}

// Dialog untuk menulis catatan baru. Mengembalikan teks catatan.
class TambahCatatanDialog extends StatefulWidget {
  const TambahCatatanDialog({super.key});

  @override
  State<TambahCatatanDialog> createState() => _TambahCatatanDialogState();
}

class _TambahCatatanDialogState extends State<TambahCatatanDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Catatan Baru'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLines: 3,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'Contoh: Disiram 200 ml, daun mulai menguning',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
