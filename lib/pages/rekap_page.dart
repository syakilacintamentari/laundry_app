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

  // Pesan error kalau database gagal dibaca
  String? pesanError;

  @override
  void initState() {
    super.initState();

    // Saat halaman pertama dibuka, langsung ambil data dari database
    _muatRekap();
  }

  // Mengambil semua pesanan dari database untuk dihitung rekapnya
  Future<void> _muatRekap() async {
    try {
      final hasil = await DatabaseHelper.instance.ambilSemuaPesanan();

      if (!mounted) return;

      setState(() {
        semuaPesanan = hasil;
        sedangMemuat = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        sedangMemuat = false;
        pesanError = 'Gagal membaca data rekap';
      });
    }
  }

  // Memformat angka rupiah sederhana, contoh: 28000 menjadi Rp28.000
  String _formatRupiah(int angka) {
    final teks = angka.toString();
    final buffer = StringBuffer();

    for (int i = 0; i < teks.length; i++) {
      if (i > 0 && (teks.length - i) % 3 == 0) buffer.write('.');
      buffer.write(teks[i]);
    }

    return 'Rp$buffer';
  }

  @override
  Widget build(BuildContext context) {
    // Tanggal hari ini dalam format tahun-bulan-tanggal,
    // contoh: 2026-12-21. Tanggal masuk pesanan disimpan
    // dengan format yang sama di awal teksnya.
    final sekarang = DateTime.now();
    final hariIni =
        '${sekarang.year}-${sekarang.month.toString().padLeft(2, '0')}-${sekarang.day.toString().padLeft(2, '0')}';

    // Bulan ini dalam format tahun-bulan, contoh: 2026-12
    final bulanIni =
        '${sekarang.year}-${sekarang.month.toString().padLeft(2, '0')}';

    // Pendapatan hari ini: pesanan Lunas yang masuk hari ini
    int pendapatanHariIni = 0;

    // Pendapatan bulan ini: pesanan Lunas yang masuk bulan ini
    int pendapatanBulanIni = 0;

    // Daftar pesanan yang belum bayar
    final belumBayar = <Map<String, dynamic>>[];

    for (final pesanan in semuaPesanan) {
      final tanggalMasuk = pesanan['tanggalMasuk'] as String;
      final totalBayar = pesanan['totalBayar'] as int;

      if (pesanan['statusPembayaran'] == 'Lunas') {
        if (tanggalMasuk.startsWith(hariIni)) {
          pendapatanHariIni += totalBayar;
        }
        if (tanggalMasuk.startsWith(bulanIni)) {
          pendapatanBulanIni += totalBayar;
        }
      } else {
        belumBayar.add(pesanan);
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,

      // Bilah aplikasi di atas halaman
      appBar: AppBar(
        title: const Text('Rekap'),
        backgroundColor: const Color(0xFFB388FF),
        foregroundColor: Colors.white,
      ),

      body: _isiHalaman(pendapatanHariIni, pendapatanBulanIni, belumBayar),
    );
  }

  // Memilih tampilan berdasarkan keadaan data:
  // masih loading, error, atau rekapnya
  Widget _isiHalaman(
    int pendapatanHariIni,
    int pendapatanBulanIni,
    List<Map<String, dynamic>> belumBayar,
  )

  {
    // Keadaan loading: data masih diambil dari database
    if (sedangMemuat) {
      return const Center(child: CircularProgressIndicator());
    }

    // Keadaan error: database gagal dibaca
    if (pesanError != null) {
      return Center(child: Text(pesanError!));
    }

     // Keadaan normal: tampilkan rekapnya
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [

        // Kartu pendapatan hari ini
        _KartuRekap(
          judul: 'Pendapatan Hari Ini',
          isi: _formatRupiah(pendapatanHariIni),
        ),
        const SizedBox(height: 12),

        // Kartu pendapatan bulan ini
        _KartuRekap(
          judul: 'Pendapatan Bulan Ini',
          isi: _formatRupiah(pendapatanBulanIni),
        ),
        const SizedBox(height: 12),

        // Kartu jumlah pesanan yang belum bayar
        _KartuRekap(
          judul: 'Pesanan Belum Bayar',
          isi: '${belumBayar.length} pesanan',
        ),
        const SizedBox(height: 24),

        // Judul daftar pesanan yang belum bayar
        const Text(
          'Daftar Belum Bayar',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),

        // Keadaan kosong: semua pesanan sudah lunas
        if (belumBayar.isEmpty)
          const Text('Semua pesanan sudah lunas, kerja bagus'),

          // Daftar nama pelanggan yang belum bayar beserta totalnya
        for (final pesanan in belumBayar)
          ListTile(
            leading: const Icon(Icons.receipt_long, color: Color(0xFF7B1FA2)),
            title: Text(pesanan['namaPelanggan'] as String),
            subtitle: Text(pesanan['namaLayanan'] as String),
            trailing: Text(
              _formatRupiah(pesanan['totalBayar'] as int),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
      ],
    );
  }
}

// Kartu sederhana untuk satu angka rekap
class _KartuRekap extends StatelessWidget {
  final String judul;
  final String isi;

  const _KartuRekap({required this.judul, required this.isi});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E5F5),
        borderRadius: BorderRadius.circular(12),
         ),
         child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(judul, style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 4),
          Text(
            isi,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF7B1FA2),
          ),
        ),
      ],
     ),
    );
  }
}





