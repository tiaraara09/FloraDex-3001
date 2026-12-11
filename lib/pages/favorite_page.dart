import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floradex_3001/providers/favorite_provider.dart';
import 'package:floradex_3001/models/model_tanaman.dart';
import 'package:floradex_3001/widgets/tanaman_tile.dart';
import 'package:floradex_3001/pages/tanaman_detail_page.dart';

class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key});

  Future<void> _hapusSemua(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Semua Favorit?'),
          content: const Text(
            'Semua tanaman yang disukai akan dihapus.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Hapus Semua'),
            ),
          ],
        );
      },
    );

    if (confirm == true && context.mounted) {
      await context.read<FavoriteProvider>().clearFavorites();
    }
  }

  @override
  Widget build(BuildContext context) {
    final favorite = context.watch<FavoriteProvider>();
    final daftar = favorite.favorites;

    return Scaffold(
      appBar: AppBar(
        title: Text('Disukai (${favorite.jumlahFavorit})'),
        actions: [
          if (daftar.isNotEmpty)
            IconButton(
              tooltip: 'Hapus semua',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _hapusSemua(context),
            ),
        ],
      ),

      body: daftar.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 65,
                    color: Theme.of(context)
                        .colorScheme
                        .secondary,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Belum ada tanaman yang disukai.',
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Tekan ikon hati pada tanaman untuk menyimpan.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: daftar.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.75,
              ),
              itemBuilder: (context, index) {
                final tanaman = daftar[index];

                return TanamanTile(
                  tanaman: tanaman,
                  isFavorite: true,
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
                        .removeFavorite(tanaman.id);
                  },
                );
              },
            ),
    );
  }
}