// Satu catatan perawatan yang ditulis pengguna untuk sebuah tanaman.
// Disimpan di SQLite lewat DatabaseHelper.
class Catatan {
  final int? id;
  final String userId;
  final String tanamanId;
  final String namaTanaman;
  final String isi;
  final DateTime dibuatPada;

  const Catatan({
    this.id,
    required this.userId,
    required this.tanamanId,
    required this.namaTanaman,
    required this.isi,
    required this.dibuatPada,
  });

  // Mengubah objek menjadi baris tabel. Nama key sama dengan nama kolom.
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'tanaman_id': tanamanId,
      'nama_tanaman': namaTanaman,
      'isi': isi,
      'dibuat_pada': dibuatPada.toIso8601String(),
    };
  }

  // Mengubah baris tabel menjadi objek Catatan.
  factory Catatan.fromMap(Map<String, Object?> map) {
    return Catatan(
      id: map['id'] as int?,
      userId: map['user_id']?.toString() ?? '',
      tanamanId: map['tanaman_id']?.toString() ?? '',
      namaTanaman: map['nama_tanaman']?.toString() ?? '',
      isi: map['isi']?.toString() ?? '',
      dibuatPada: DateTime.tryParse(map['dibuat_pada']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
