import 'package:flutter/material.dart';
import '../database/database_helper.dart';

//=================================================================
// halaman tambah pesanan
class TambahPesananPage extends StatefulWidget {
  const TambahPesananPage({super.key});

  @override
  State<TambahPesananPage> createState() => _TambahPesananPageState();
}

class _TambahPesananPageState extends State<TambahPesananPage> {

  // data pilihan
  final List<String> daftarPelanggan = ['Sari', 'Pak RT', 'Mbak Dewi'];
  final Map<String, int> daftarLayanan = {
    'Cuci Kering': 6000,
    'Cuci Setrika': 8000,
  };

// pilihan dan isi form
String? pelangganTerpilih;
int? pelangganIdTerpilih;
String? layananTerpilih;
int? layananIdTerpilih;
int hargaLayananTerpilih = 0;

final TextEditingController beratController = TextEditingController();
final TextEditingController catatanController = TextEditingController();

  // Data pelanggan dan layanan yang diambil dari database
  List<Map<String, dynamic>> pelangganDariDatabase = [];
  List<Map<String, dynamic>> layananDariDatabase = [];

  // Penanda pilihan masih dimuat dari database
  bool sedangMemuatPilihan = true;

  @override
  void initState() {
    super.initState();

    // Ambil pilihan pelanggan dan layanan saat halaman dibuka
    _ambilPilihanDariDatabase();
  }

  // Mengambil semua pelanggan dan layanan dari database
  Future<void> _ambilPilihanDariDatabase() async {
    final pelanggan =
        await DatabaseHelper.instance.ambilSemuaPelanggan();
    final layanan =
        await DatabaseHelper.instance.ambilSemuaLayanan();

    if (!mounted) return;

    setState(() {
      pelangganDariDatabase = pelanggan;
      layananDariDatabase = layanan;
      sedangMemuatPilihan = false;
    });
  }

// menghitung total bayar otomatis
int get totalBayar {
    final harga = daftarLayanan[layananTerpilih] ?? 0;
    //final berat = double.tryParse(beratController.text) ?? 0;
     final berat = double.tryParse(beratController.text.replaceAll(',', '.')) ?? 0; //agar bisa membaca koma
    return (berat * harga).round();
  }

  // MEMFORMAT ANGKA RUPIAH
  String _formatRupiah(int angka) {
    final teks = angka.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < teks.length; i++) {
      if (i > 0 && (teks.length - i) % 3 == 0) buffer.write('.');
      buffer.write(teks[i]);
    }
    return 'Rp$buffer';
  }

// buttom simpan
Future<void> _simpanPesanan() async {
    // Validasi pelanggan, layanan, dan berat wajib diisi
    if (pelangganTerpilih == null ||
        layananTerpilih == null ||
        beratController.text.trim().isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('lengkapi pelanggan, layanan, dan berat dulu ya'),
       ),
      );
      return;
    }
    
    //berat dibaca dari form,koma diubah menjadi titik
    //agar 3,5 dan 3.5 sama sama terbaca
    final berat = double.tryParse(beratController.text.replaceAll(',', '.')) ?? 0;
    try{

       // Mencari id pelanggan dan id layanan dari nama yang dipilih
      final pelangganId = await DatabaseHelper.instance
          .cariAtauBuatPelanggan(pelangganTerpilih!);
      final layananId = await DatabaseHelper.instance.cariAtauBuatLayanan(
        layananTerpilih!,
        daftarLayanan[layananTerpilih] ?? 0,
      );

        // Menyimpan pesanan baru ke tabel pesanan
      // Status awalnya Diterima dan Belum Bayar
      await DatabaseHelper.instance.simpanPesanan({
        'pelangganId': pelangganId,
        'layananId': layananId,
        'beratKg': berat,
        'catatanIsi': catatanController.text.trim(),
        'totalBayar': totalBayar,
        'statusCucian': 'Diterima',
        'statusPembayaran': 'Belum Bayar',
        'tanggalMasuk': DateTime.now().toIso8601String(),
      });
     if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pesanan berhasil disimpan')),
      );
      Navigator.pop(context);
    } catch (e) {
      // Kalau penyimpanan gagal, tampilkan pesan supaya tidak diam saja
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan pesanan, coba lagi ya')),
      );
    }
  }
  
  @override
  void dispose() {
    // Membersihkan controller saat halaman ditutup
    beratController.dispose();
    catatanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Warna latar halaman
      backgroundColor: Colors.white,

       // Bilah aplikasi di atas halaman
      appBar: AppBar(
        title: const Text('Tambah Pesanan'),
        backgroundColor: const Color(0xFFB388FF),
        foregroundColor: Colors.white,
      ),
      // Isi halaman: form yang bisa digeser ke bawah
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
           // Pilihan pelanggan
          DropdownButtonFormField<int>(
            decoration: const InputDecoration(
              labelText: 'Pelanggan',
              border: OutlineInputBorder(),
            ),
            value: pelangganIdTerpilih,
            items: pelangganDariDatabase
                .map((pelanggan) => DropdownMenuItem<int>(
                      value: pelanggan['id'] as int,
                      child: Text(pelanggan['nama'] as String),
                    ))
                .toList(),
            onChanged: (nilai) {
              setState(() => pelangganIdTerpilih = nilai);
            },
          ),
          const SizedBox(height: 16),

          // Pilihan layanan beserta harganya
          DropdownButtonFormField<int>(
            decoration: const InputDecoration(
              labelText: 'Layanan',
              border: OutlineInputBorder(),
            ),
            value: layananIdTerpilih,
            items: layananDariDatabase
                .map(
                  (layanan) => DropdownMenuItem<int>(
                    value: layanan['id'] as int,
                    child: Text(
                      '${layanan['namaLayanan']} - ${_formatRupiah(layanan['hargaPerKg'] as int)}/kg',
                    ),
                  ),
                )
                .toList(),
            onChanged: (nilai) {
              setState(() {
                layananIdTerpilih = nilai;
                hargaLayananTerpilih = layananDariDatabase
                    .firstWhere((layanan) => layanan['id'] == nilai)['hargaPerKg'] as int;
              });
            },
          ),
          const SizedBox(height: 16),

          // Kolom berat cucian dalam kilogram
          // Setiap ketikan memperbarui total bayar otomatis
          TextField(
            controller: beratController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Berat cucian (kg)',
              hintText: 'Contoh: 3.5',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),

          // Kolom catatan isi cucian, biar tidak tertukar
          TextField(
            controller: catatanController,
            decoration: const InputDecoration(
              labelText: 'Catatan isi cucian',
              hintText: 'Contoh: 5 baju, 3 celana, 1 mukena',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),

           // Total bayar yang terhitung otomatis
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Bayar',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                _formatRupiah(totalBayar),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF7B1FA2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

           // buttom simpan pesanan
          ElevatedButton(
            onPressed: _simpanPesanan,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF48FB1),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Simpan Pesanan'),
          ),
        ],
      ),
    );
  }
}