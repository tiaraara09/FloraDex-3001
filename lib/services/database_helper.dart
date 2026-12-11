import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'package:floradex_3001/models/model_catatan.dart';

// Mengelola database SQLite lokal untuk catatan perawatan tanaman.
//
// Nama database : floradex.db
// Versi         : 1
// Tabel         : catatan_tanaman
// Kolom         : id, user_id, tanaman_id, nama_tanaman, isi, dibuat_pada
class DatabaseHelper {
  DatabaseHelper._();

  // Satu objek dipakai bersama oleh seluruh aplikasi.
  static final DatabaseHelper instance = DatabaseHelper._();

  static const String namaDatabase = 'floradex.db';
  static const int versiDatabase = 1;

  static const String tabelCatatan = 'catatan_tanaman';
  static const String kolomId = 'id';
  static const String kolomUserId = 'user_id';
  static const String kolomTanamanId = 'tanaman_id';
  static const String kolomNamaTanaman = 'nama_tanaman';
  static const String kolomIsi = 'isi';
  static const String kolomDibuatPada = 'dibuat_pada';

  Future<Database>? _database;

  // Database dibuka sekali, lalu objek yang sama dipakai lagi.
  Future<Database> get database => _database ??= _bukaDatabase();

  Future<Database> _bukaDatabase() async {
    final lokasi = join(await getDatabasesPath(), namaDatabase);

    return openDatabase(
      lokasi,
      version: versiDatabase,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // Dipanggil sekali saat database belum ada di perangkat.
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tabelCatatan (
        $kolomId INTEGER PRIMARY KEY AUTOINCREMENT,
        $kolomUserId TEXT NOT NULL,
        $kolomTanamanId TEXT NOT NULL,
        $kolomNamaTanaman TEXT NOT NULL,
        $kolomIsi TEXT NOT NULL,
        $kolomDibuatPada TEXT NOT NULL
      )
    ''');
  }

  // Dipanggil bila versiDatabase dinaikkan dan database lama sudah ada.
  // onCreate tidak dijalankan lagi, jadi perubahan struktur ditulis di sini.
  Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Contoh bila versiDatabase diubah menjadi 2:
    // if (oldVersion < 2) {
    //   await db.execute(
    //     'ALTER TABLE $tabelCatatan ADD COLUMN kategori TEXT',
    //   );
    // }
  }

  // Tambah: menyimpan catatan baru dan mengembalikan id-nya.
  Future<int> tambahCatatan(Catatan catatan) async {
    final db = await database;

    return db.insert(tabelCatatan, catatan.toMap()..remove(kolomId));
  }

  // Tampil: mengambil catatan milik pengguna, terbaru di atas.
  // Bila tanamanId diisi, hanya catatan untuk tanaman itu yang diambil.
  Future<List<Catatan>> ambilCatatan({
    required String userId,
    String? tanamanId,
  }) async {
    final db = await database;

    final rows = await db.query(
      tabelCatatan,
      where: tanamanId == null
          ? '$kolomUserId = ?'
          : '$kolomUserId = ? AND $kolomTanamanId = ?',
      whereArgs: tanamanId == null ? [userId] : [userId, tanamanId],
      orderBy: '$kolomDibuatPada DESC',
    );

    return rows.map(Catatan.fromMap).toList();
  }

  // Hapus: menghapus satu catatan berdasarkan id.
  Future<int> hapusCatatan(int id) async {
    final db = await database;

    return db.delete(
      tabelCatatan,
      where: '$kolomId = ?',
      whereArgs: [id],
    );
  }
}
