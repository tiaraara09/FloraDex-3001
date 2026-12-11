import 'package:flutter/material.dart';

import 'package:floradex_3001/models/model_tanaman.dart';

// Tag Hero dipakai bersama oleh kartu tanaman dan halaman detail,
// sehingga gambar "terbang" dari daftar ke halaman detail.
String heroTagTanaman(String id) => 'gambar-tanaman-$id';

class TanamanTile extends StatelessWidget {
  final Tanaman tanaman;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;
  final bool isFavorite;

  const TanamanTile({
    super.key,
    required this.tanaman,
    required this.onTap,
    required this.onFavoriteTap,
    required this.isFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      child: Stack(
        children: [
          // Seluruh kartu membuka detail tanaman.
          Positioned.fill(
            child: InkWell(
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Hero(
                      tag: heroTagTanaman(tanaman.id),
                      child: SizedBox(
                        width: double.infinity,
                        child: tanaman.gambar.isNotEmpty
                            ? Image.network(
                                tanaman.gambar,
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
                                      size: 40,
                                    ),
                                  );
                                },
                              )
                            : const Center(
                                child: Icon(
                                  Icons.eco,
                                  size: 40,
                                ),
                              ),
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Text(
                      tanaman.nama,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Tombol favorit.
          Positioned(
            top: 5,
            right: 5,
            child: Material(
              color: Colors.white.withValues(alpha: 0.9),
              shape: const CircleBorder(),
              child: IconButton(
                onPressed: onFavoriteTap,
                tooltip: isFavorite
                    ? 'Hapus dari favorit'
                    : 'Tambahkan ke favorit',
                icon: FavoriteIcon(isFavorite: isFavorite),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Ikon hati dengan animasi membesar saat status favorit berubah.
class FavoriteIcon extends StatelessWidget {
  final bool isFavorite;
  final Color? warnaKosong;

  const FavoriteIcon({
    super.key,
    required this.isFavorite,
    this.warnaKosong = Colors.grey,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) {
        return ScaleTransition(
          scale: CurvedAnimation(
            parent: animation,
            curve: Curves.elasticOut,
          ),
          child: child,
        );
      },
      child: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        // Key berbeda membuat AnimatedSwitcher menjalankan animasi.
        key: ValueKey<bool>(isFavorite),
        color: isFavorite ? Colors.red : warnaKosong,
      ),
    );
  }
}
