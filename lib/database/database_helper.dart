import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

// =============================================================
// DATABASE HELPER
// Satu tempat untuk membuka database dan membuat tabel.
// Tabelnya ada tiga: pelanggan, layanan, dan pesanan.
class DatabaseHelper {
  // -----------------------------------------------------------
  // SATU INSTANCE SAJA
  // Database dibuka lewat satu pintu yang sama di seluruh aplikasi.
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

   // -----------------------------------------------------------
  // MENGAMBIL DATABASE
  // Kalau database belum dibuka, buka dulu. Kalau sudah, pakai yang ada.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('laundryku.db');
    return _database!;
  }

   // -----------------------------------------------------------
  // MEMBUKA FILE DATABASE
  // File laundryku.db disimpan di folder database bawaan HP.
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  // -----------------------------------------------------------
  // MEMBUAT TABEL
  // Dipanggil sekali saat database pertama kali dibuat.
  Future _createDB(Database db, int version) async {
    // Tabel pelanggan: id, nama, nomor HP, dan alamat
    await db.execute('''
      CREATE TABLE pelanggan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        noHp TEXT NOT NULL,
        alamat TEXT
      )
    ''');

     // Tabel layanan: id, nama layanan, harga per kg, estimasi selesai
    await db.execute('''
      CREATE TABLE layanan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        namaLayanan TEXT NOT NULL,
        hargaPerKg INTEGER NOT NULL,
        estimasiSelesai TEXT
      )
    ''');

    // Tabel pesanan: menyimpan id pelanggan dan id layanan,
    // berat, catatan isi cucian, total, status cucian,
    // status pembayaran, dan tanggal masuk
    await db.execute('''
      CREATE TABLE pesanan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pelangganId INTEGER NOT NULL,
        layananId INTEGER NOT NULL,
        beratKg REAL NOT NULL,
        catatanIsi TEXT,
        totalBayar INTEGER NOT NULL,
        statusCucian TEXT NOT NULL,
        statusPembayaran TEXT NOT NULL,
        tanggalMasuk TEXT NOT NULL,
        FOREIGN KEY (pelangganId) REFERENCES pelanggan (id),
        FOREIGN KEY (layananId) REFERENCES layanan (id)
      )
    ''');
  }

   // -----------------------------------------------------------
  // MENYIMPAN PESANAN BARU
  // Data pesanan dikirim sebagai Map, lalu dimasukkan ke tabel pesanan.
  Future<int> simpanPesanan(Map<String, dynamic> dataPesanan) async {
    final db = await instance.database;
    return await db.insert('pesanan', dataPesanan);
  }

  // -----------------------------------------------------------
  // MENGAMBIL SEMUA PESANAN
  // Pesanan diambil beserta nama pelanggan dan nama layanan
  // dengan menggabungkan tiga tabel, yang terbaru di atas.
  Future<List<Map<String, dynamic>>> ambilSemuaPesanan() async {
    final db = await instance.database;
    return await db.rawQuery('''
      SELECT pesanan.*, pelanggan.nama AS namaPelanggan,
             layanan.namaLayanan AS namaLayanan
      FROM pesanan
      JOIN pelanggan ON pesanan.pelangganId = pelanggan.id
      JOIN layanan ON pesanan.layananId = layanan.id
      ORDER BY pesanan.id DESC
    ''');
  }

    // -----------------------------------------------------------
  // MENCARI ATAU MEMBUAT PELANGGAN
  // Form memilih nama pelanggan, sedangkan tabel pesanan
  // menyimpan id pelanggan. Fungsi ini mencari nama itu di
  // tabel pelanggan. Kalau sudah ada, id lamanya dipakai lagi
  // supaya pelanggan yang sama tidak tercatat dua kali.
  // Kalau belum ada, baris pelanggan baru dibuat.
  Future<int> cariAtauBuatPelanggan(String nama) async {
    final db = await instance.database;
    final hasil = await db.query(
      'pelanggan',
      where: 'nama = ?',
      whereArgs: [nama],
      limit: 1,
    );
    if (hasil.isNotEmpty) {
      return hasil.first['id'] as int;
    }
    return await db.insert('pelanggan', {
      'nama': nama,
      'noHp': '-',
      'alamat': '',
    });
  }

  // -----------------------------------------------------------
  // MENCARI ATAU MEMBUAT LAYANAN
  // Sama seperti pelanggan: nama layanan dari form dicarikan
  // id-nya di tabel layanan, atau dibuatkan kalau belum ada.
  Future<int> cariAtauBuatLayanan(String namaLayanan, int hargaPerKg) async {
    final db = await instance.database;
    final hasil = await db.query(
      'layanan',
      where: 'namaLayanan = ?',
      whereArgs: [namaLayanan],
      limit: 1,
    );
    if (hasil.isNotEmpty) {
      return hasil.first['id'] as int;
    }
    return await db.insert('layanan', {
      'namaLayanan': namaLayanan,
      'hargaPerKg': hargaPerKg,
      'estimasiSelesai': '',
    });
  }

  // -----------------------------------------------------------
  // MENGUBAH STATUS PESANAN
  // Mengubah status cucian dan status pembayaran satu pesanan
  // berdasarkan id-nya. Contohnya cucian yang tadinya Diterima
  // diubah menjadi Dicuci, atau pembayaran menjadi Lunas.
  Future<int> ubahStatusPesanan(
    int id,
    String statusCucian,
    String statusPembayaran,
  ) async {
    final db = await instance.database;
    return await db.update(
      'pesanan',
      {
        'statusCucian': statusCucian,
        'statusPembayaran': statusPembayaran,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

//---------------------------------------------------------------------
//MENGAMBIL SEMUA PELANGGAN
//Semua pelanggan diambil dari tabel, urut nama A sampai Z.
Future<List<Map<String, dynamic>>>ambilSemuaPelanggan() async{
  final db = await instance.database;
  return await db.query('pelanggan', orderBy: 'nama ASC');
}

//---------------------------------------------------------------------------------
//MENAMBAH PELANGGAN BARU
//Nama, nomor HP, dan alamat dimasukkan ke tabel pelanggan.
Future<int> tambahPelanggan(Map<String, dynamic> data) async{
  final db = await instance.database;
  return await db.insert('pelanggan', data);
}

//---------------------------------------------------------------------
//MENGUBAH PELANGGAN
//Data pelanggan diubah berdasarkan id-nya.
Future<int> ubahPelanggan(int id, Map<String, dynamic> data) async{
  final db = await instance.database;
  return await db.update('pelanggan', data, where: 'id = ?', whereArgs: [id],
  );
}

//-------------------------------------------------------------------------
//MENGHAPUS PELANGGAN
//Baris pelanggan dihapus berdasarkan id-nya.
Future<int> hapusPelanggan(int id) async{
  final db = await instance.database;

  return await db.delete(
    'pelanggan',
    where: 'id = ?',
    whereArgs: [id],
  );
}

//-------------------------------------------------------------------------------
//MENGAMBIL SEMUA LAYANAN
//Semua layanan diambil dari tabel, urut nama A sampai Z.
Future<List<Map<String, dynamic>>>ambilSemuaLayanan() async{
  final db = await instance.database;
  return await db.query('layanan', orderBy: 'namaLayanan ASC');
}

//-----------------------------------------------------------------------------
//MENAMBAH LAYANAN BARU
//Nama layanan, harga per kg, dan estimasi selesai
//dimasukkan ke tabel layanan
Future<int> tambahLayanan(Map<String, dynamic> data) async{
  final db = await instance.database;
  return await db.insert('layanan', data);
}

//----------------------------------------------------------------------------------
//MENGUBAH LAYANAN
//Data layanan diubah berdasarkan id-nya.
Future<int> ubahLayanan(int id, Map<String, dynamic> data) async{
  final db = await instance.database;

  return await db.update('layanan', data, where: 'id = ?', whereArgs: [id],
  );
}

//---------------------------------------------------------------------------------------
//MENGHAPUS LAYANAN
//Baris layanan dihapus berdasarkan id-nya.
Future<int> hapusLayanan(int id) async{
  final db = await instance.database;
  return await db.delete(
    'layanan',
    where: 'id = ?',
    whereArgs: [id],
  );
}
}