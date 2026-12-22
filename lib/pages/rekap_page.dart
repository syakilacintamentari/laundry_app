import 'package:flutter/material.dart';

import '../database/database_helper.dart';

// =============================================================
// halaman rekap pendapatan dan pesanan
// Menampilkan pendapatan hari ini, pendapatan bulan ini,
// jumlah pesanan yang belum bayar, dan daftarnya.
// Pendapatan dihitung dari pesanan yang statusnya Lunas,
// berdasarkan tanggal masuk pesanan.

class RekapPage extends StatefulWidget {
  const RekapPage({super.key});

  @override
  State<RekapPage> createState() => _RekapPageState();
}

class _RekapPageState extends State<RekapPage> {

  // Semua pesanan yang dibaca dari database
  List<Map<String, dynamic>> semuaPesanan = [];

   // Penanda halaman masih mengambil data dari database
  bool sedangMemuat = true;

}