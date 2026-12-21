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