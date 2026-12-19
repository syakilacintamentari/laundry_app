import 'package:flutter/material.dart';

// data pesanan laundry
class Pesanan {
  final String namaPelanggan; // nama pelanggan pemilik cucian
  final String layanan; // contoh: Cuci Kering, Cuci Setrika
  final double beratKg; // berat cucian dalam kilogram
  final int totalBayar; // total harga dalam rupiah
  final String statusCucian; // Diterima, Dicuci, Selesai, Diambil
  final String statusBayar; // Lunas atau Belum Bayar
  final String catatanIsi; // isi cucian, biar tidak tertukar

  const Pesanan({
    required this.namaPelanggan,
    required this.layanan,
    required this.beratKg,
    required this.totalBayar,
    required this.statusCucian,
    required this.statusBayar,
    required this.catatanIsi,
  });
}

// halaman daftar pesanan
class DaftarPesananPage extends StatelessWidget {
  const DaftarPesananPage({super.key});