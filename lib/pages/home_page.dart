import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floradex_3001/models/model_tanaman.dart';
import 'package:floradex_3001/services/tanaman_service.dart';
import 'package:floradex_3001/providers/favorite_provider.dart';
import 'package:floradex_3001/widgets/tanaman_tile.dart';
import 'package:floradex_3001/widgets/app_drawer.dart';
import 'package:floradex_3001/pages/tanaman_detail_page.dart';
import 'package:floradex_3001/pages/favorite_page.dart';

class HomePage extends StatefulWidget {
  // Bisa diganti dengan service palsu saat pengujian.
  final TanamanService? service;

  const HomePage({super.key, this.service});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final TanamanService _service =
      widget.service ?? TanamanService();

  List<Tanaman> daftarTanaman = [];

  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    muatTanaman();
  }

  // Mengambil daftar tanaman dari API halaman 30.
  Future<void> muatTanaman() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final hasil = await _service.fetchTanaman(page: 30);

      if (!mounted) return;

      setState(() {
        daftarTanaman = hasil;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  void dispose() {
    _service.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final favorite = context.watch<FavoriteProvider>();

    return Scaffold(
      appBar: AppBar(
        // Judul aplikasi dengan logo di sebelah kiri nama.
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/logo.png',
              height: 28,
              width: 28,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.eco);
              },
            ),
            const SizedBox(width: 8),
            const Text(
              'FloraDex',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Disukai',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FavoritePage(),
                ),
              );
            },
            icon: Badge(
              isLabelVisible: favorite.jumlahFavorit > 0,
              label: Text('${favorite.jumlahFavorit}'),
              child: const Icon(Icons.favorite_border),
            ),
          ),
        ],
      ),

      drawer: const AppDrawer(),

      body: _buildBody(favorite),
    );
  }

  Widget _buildBody(FavoriteProvider favorite) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.wifi_off,
                size: 55,
              ),
              const SizedBox(height: 12),
              const Text(
                'Tanaman tidak dapat dimuat.',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                error!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: muatTanaman,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (daftarTanaman.isEmpty) {
      return RefreshIndicator(
        onRefresh: muatTanaman,
        child: ListView(
          children: const [
            SizedBox(height: 200),
            Center(
              child: Text('Tidak ada tanaman yang tersedia.'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: muatTanaman,
      child: GridView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: daftarTanaman.length,
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.75,
        ),
        itemBuilder: (context, index) {
          final tanaman = daftarTanaman[index];

          return TanamanTile(
            tanaman: tanaman,
            isFavorite: favorite.isFavorite(tanaman.id),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TanamanDetailPage(
                    tanaman: tanaman,
                  ),
                ),
              );
            },
            onFavoriteTap: () {
              context
                  .read<FavoriteProvider>()
                  .toggleFavorite(tanaman);
            },
          );
        },
      ),
    );
  }
}