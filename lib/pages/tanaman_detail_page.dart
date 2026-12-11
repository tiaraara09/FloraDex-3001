import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floradex_3001/models/model_tanaman.dart';
import 'package:floradex_3001/providers/auth_provider.dart';
import 'package:floradex_3001/providers/favorite_provider.dart';
import 'package:floradex_3001/services/tanaman_service.dart';
import 'package:floradex_3001/widgets/catatan_section.dart';
import 'package:floradex_3001/widgets/tanaman_tile.dart';

class TanamanDetailPage extends StatefulWidget {
  final Tanaman tanaman;

  // Bisa diganti dengan service palsu saat pengujian.
  final TanamanService? service;

  const TanamanDetailPage({
    super.key,
    required this.tanaman,
    this.service,
  });

  @override
  State<TanamanDetailPage> createState() =>
      _TanamanDetailPageState();
}

class _TanamanDetailPageState
    extends State<TanamanDetailPage> {
  late final TanamanService _service =
      widget.service ?? TanamanService();

  late Future<Tanaman> _detailFuture;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  void _loadDetail() {
    _detailFuture = _service.fetchDetailTanaman(
      widget.tanaman,
    );
  }

  void _retry() {
    setState(() {
      _loadDetail();
    });
  }

  @override
  void dispose() {
    _service.close();
    super.dispose();
  }

  Widget _buildImage(String imageUrl) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 300,
        ),
        child: AspectRatio(
          aspectRatio: 1,
          child: Hero(
            tag: heroTagTanaman(widget.tanaman.id),
            child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    loadingBuilder: (
                      context,
                      child,
                      progress,
                    ) {
                      if (progress == null) return child;

                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(
                          Icons.broken_image,
                          size: 55,
                        ),
                      );
                    },
                  )
                : const Center(
                    child: Icon(
                      Icons.eco,
                      size: 55,
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content.isNotEmpty
                ? content
                : 'Informasi belum tersedia.',
            style: const TextStyle(
              fontSize: 15,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  // Menambah atau menghapus favorit. Disimpan di SharedPreferences
  // oleh FavoriteProvider, jadi tetap ada setelah aplikasi ditutup.
  Future<void> _toggleFavorite(Tanaman tanaman) async {
    final favorite = context.read<FavoriteProvider>();
    final sudahFavorit = favorite.isFavorite(tanaman.id);

    await favorite.toggleFavorite(tanaman);

    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            sudahFavorit
                ? '${tanaman.nama} dihapus dari favorit.'
                : '${tanaman.nama} ditambahkan ke favorit.',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isFavorite = context
        .watch<FavoriteProvider>()
        .isFavorite(widget.tanaman.id);

    final userId = context.select<AuthProvider, String>(
      (auth) => auth.user?.uid ?? '',
    );

    return FutureBuilder<Tanaman>(
      future: _detailFuture,
      builder: (context, snapshot) {
        // Gunakan data awal selama detail dimuat.
        final tanaman = snapshot.data ?? widget.tanaman;

        return Scaffold(
          appBar: AppBar(
            title: Text(widget.tanaman.nama),
            actions: [
              IconButton(
                tooltip: isFavorite
                    ? 'Hapus dari favorit'
                    : 'Tambahkan ke favorit',
                onPressed: () => _toggleFavorite(tanaman),
                icon: FavoriteIcon(
                  isFavorite: isFavorite,
                  warnaKosong: null,
                ),
              ),
            ],
          ),
          body: _buildBody(context, snapshot, tanaman, userId),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    AsyncSnapshot<Tanaman> snapshot,
    Tanaman tanaman,
    String userId,
  ) {
    final isLoading =
        snapshot.connectionState == ConnectionState.waiting;

    final hasError = snapshot.hasError;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),

          _buildImage(tanaman.gambar),

          const SizedBox(height: 22),

          Text(
            tanaman.nama,
            style: Theme.of(context)
                .textTheme
                .headlineSmall,
          ),

          const SizedBox(height: 6),

          Text(
            tanaman.namaLatin.isNotEmpty
                ? tanaman.namaLatin
                : 'Nama latin tidak tersedia.',
            style: const TextStyle(
              fontStyle: FontStyle.italic,
              color: Colors.grey,
            ),
          ),

          const SizedBox(height: 24),

          if (isLoading)
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(),
                SizedBox(height: 8),
                Text('Memuat informasi tanaman...'),
                SizedBox(height: 20),
              ],
            ),

          if (hasError)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    const Icon(
                      Icons.wifi_off,
                      size: 35,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Detail tanaman gagal dimuat.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: _retry,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            ),

          _buildSection(
            'Perawatan Tanaman',
            tanaman.perawatan,
          ),

          _buildSection(
            'Deskripsi Tanaman',
            tanaman.deskripsi,
          ),

          if (userId.isNotEmpty)
            CatatanSection(
              key: ValueKey('catatan-${widget.tanaman.id}'),
              tanaman: widget.tanaman,
              userId: userId,
            ),
        ],
      ),
    );
  }
}
