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