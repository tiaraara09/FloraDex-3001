class Tanaman {
  final String id;
  final String nama;
  final String namaLatin;
  final String gambar;
  final String perawatan;
  final String deskripsi;

  const Tanaman({
    required this.id,
    required this.nama,
    required this.namaLatin,
    this.gambar = '',
    this.perawatan = '',
    this.deskripsi = '',
  });

  // Mengubah data species-list menjadi objek Tanaman
  factory Tanaman.fromJson(Map<String, dynamic> json) {
    final image = json['default_image'] is Map
        ? json['default_image'] as Map<String, dynamic>
        : <String, dynamic>{};

    return Tanaman(
      id: json['id']?.toString() ?? '',
      nama: json['common_name']?.toString() ?? 'Tanpa Nama',
      namaLatin: _toText(json['scientific_name']),
      gambar: image['small_url']?.toString() ??
          image['medium_url']?.toString() ??
          '',
    );
  }

  // Mengubah data species/details menjadi objek Tanaman
  factory Tanaman.fromDetailJson(
    Map<String, dynamic> json,
    Tanaman tanamanAwal,
  ) {
    final image = json['default_image'] is Map
        ? json['default_image'] as Map<String, dynamic>
        : <String, dynamic>{};

    final watering = _toText(json['watering']);
    final sunlight = _toText(json['sunlight']);

    final informasiPerawatan = [
      if (watering.isNotEmpty) 'Penyiraman: $watering',
      if (sunlight.isNotEmpty) 'Cahaya matahari: $sunlight',
    ].join('\n');

    return Tanaman(
      id: tanamanAwal.id,
      nama: json['common_name']?.toString() ?? tanamanAwal.nama,
      namaLatin: json['scientific_name'] != null
          ? _toText(json['scientific_name'])
          : tanamanAwal.namaLatin,
      gambar: image['medium_url']?.toString() ??
          image['regular_url']?.toString() ??
          tanamanAwal.gambar,
      perawatan: informasiPerawatan,
      deskripsi: json['description']?.toString() ?? '',
    );
  }
}

// Membaca data yang bentuknya String atau List
String _toText(dynamic value) {
  if (value == null) return '';

  if (value is List) {
    return value.map((e) => e.toString()).join(', ');
  }

  return value.toString();
}