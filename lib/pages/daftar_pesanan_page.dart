import 'package:flutter/material.dart';
import 'tambah_pesanan_page.dart';
import '../database/database_helper.dart';
import 'rekap_page.dart';

//=================================================================
// data pesanan laundry
class Pesanan {
  final int id; // nomor pesanan di database, untuk mengubah statusnya
  final String namaPelanggan; // nama pelanggan pemilik cucian
  final String layanan; // contoh: Cuci Kering, Cuci Setrika
  final double beratKg; // berat cucian dalam kilogram
  final int totalBayar; // total harga dalam rupiah
  final String statusCucian; // Diterima, Dicuci, Selesai, Diambil
  final String statusBayar; // Lunas atau Belum Bayar
  final String catatanIsi; // isi cucian, biar tidak tertukar

  const Pesanan({
    required this.id,
    required this.namaPelanggan,
    required this.layanan,
    required this.beratKg,
    required this.totalBayar,
    required this.statusCucian,
    required this.statusBayar,
    required this.catatanIsi,
  });
}
//====================================================================
// halaman daftar pesanan
class DaftarPesananPage extends StatefulWidget {
  const DaftarPesananPage({super.key});

  @override
  State<DaftarPesananPage> createState() => _DaftarPesananPageState();
}

class _DaftarPesananPageState extends State<DaftarPesananPage> {
  // Daftar pesanan yang dibaca dari database
  List<Pesanan> daftarPesanan = [];

   // Penanda halaman masih mengambil data dari database
  bool sedangMemuat = true;

  // Pesan error kalau database gagal dibaca
  String? pesanError;

  // Kata kunci pencarian nama pelanggan yang diketik pengguna
  String kataKunci = '';

   @override
  void initState() {
    super.initState();
    // Saat halaman pertama dibuka, langsung ambil data dari database
    _muatPesanan();
  }

  // =================================================================
  // mengambil pesanan dari database, lalu diubah menjadi objek Pesanan
  // Hasil dari database diubah menjadi objek Pesanan supaya
  // kartu pesanan yang sudah ada tetap bisa dipakai.
  Future<void> _muatPesanan() async {
    setState(() {
      sedangMemuat = true;
      pesanError = null;
    });
    try {
      final hasil = await DatabaseHelper.instance.ambilSemuaPesanan();

      if (!mounted) return;
      setState(() {
        daftarPesanan = hasil.map((baris) {
          return Pesanan(
            id: baris['id'] as int,
            namaPelanggan: baris['namaPelanggan'] as String,
            layanan: baris['namaLayanan'] as String,
            beratKg: (baris['beratKg'] as num).toDouble(),
            totalBayar: baris['totalBayar'] as int,
            statusCucian: baris['statusCucian'] as String,
            statusBayar: baris['statusPembayaran'] as String,
            catatanIsi: (baris['catatanIsi'] as String?) ?? '',
          );

          }).toList();
        sedangMemuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        sedangMemuat = false;
        pesanError = 'Gagal membaca data pesanan';
      });
    }
  }

  // =========================================================
  // memilih status baru
  // Menampilkan kotak pilihan status cucian dan status
  // pembayaran. Kalau tombol Simpan ditekan, status barunya
  // disimpan ke database lalu daftarnya dimuat ulang.
  Future<void> _pilihStatus(Pesanan pesanan) async {

    // Pilihan awalnya mengikuti status pesanan saat ini
    String statusCucian = pesanan.statusCucian;
    String statusBayar = pesanan.statusBayar;

    final disimpan = await showDialog<bool>(
      context: context,
      builder: (context) {

     // StatefulBuilder supaya pilihan di dalam kotak
        // bisa berubah saat pengguna memilih yang lain
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text('Status ${pesanan.namaPelanggan}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                   // Pilihan status cucian, urut dari awal sampai diambil
                  DropdownButtonFormField<String>(
                    value: statusCucian,
                    decoration: const InputDecoration(
                      labelText: 'Status cucian',
                    ),

                    items: const ['Diterima', 'Dicuci', 'Selesai', 'Diambil']
                        .map(
                          (status) => DropdownMenuItem(
                            value: status,
                            child: Text(status),
                          ),
                        )

                         .toList(),
                    onChanged: (nilai) {
                      if (nilai != null) {
                        setStateDialog(() => statusCucian = nilai);
                      }
                    },
                  ),
                  const SizedBox(height: 12),

                   // Pilihan status pembayaran
                  DropdownButtonFormField<String>(
                    value: statusBayar,
                    decoration: const InputDecoration(
                      labelText: 'Status pembayaran',
                    ),
                    items: const ['Belum Bayar', 'Lunas']
                        .map(
                          (status) => DropdownMenuItem(
                            value: status,
                            child: Text(status),
                          ),
                        )

                         .toList(),
                    onChanged: (nilai) {
                      if (nilai != null) {
                        setStateDialog(() => statusBayar = nilai);
                      }
                    },
                  ),
                ],
              ),


                         actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    // Kalau pengguna menekan Batal, tidak ada yang diubah
    if (disimpan != true) return;

    try {

      // Menyimpan status baru ke database berdasarkan id pesanan
      await DatabaseHelper.instance.ubahStatusPesanan(
        pesanan.id,
        statusCucian,
        statusBayar,
      );

      // Daftar dimuat ulang supaya label statusnya langsung berubah
      _muatPesanan();
    } catch (e) {

      // Kalau gagal, tampilkan pesan supaya tidak diam saja
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal mengubah status, coba lagi ya')),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(

      //warna background halaman
      backgroundColor: Colors.white,

      //Bilah aplikasi di atas halaman
      appBar:AppBar(
        title:const Text('Daftar Pesanan'),
        backgroundColor: const Color(0xFFB388ff),
        foregroundColor: Colors.white,
        
         // Tombol membuka halaman rekap
        actions: [
          IconButton(
            icon: const Icon(Icons.assessment),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const RekapPage()),
              );
            },
          ),
        ],
      ),

      //isi halaman daftar kartu pesanan
      //isi halaman: loading, error, kosong, atau daftar kartu pesanan
      fix(pesanan): hapus body ganda daftar pesanan

      //isi halaman: kolom pencarian di atas, daftar pesanan di bawahnya
      body: Column(
        children: [

          // Kolom pencarian nama pelanggan
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Cari pelanggan',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (nilai) {
                // Setiap huruf yang diketik langsung menyaring daftar
                setState(() {
                  kataKunci = nilai;
                });
              },
            ),
          ),

          // Daftar pesanan mengisi sisa ruang di bawah kolom pencarian
          Expanded(child: _isiHalaman()),
        ],
      ),
          
      //button plus dibawah
      floatingActionButton: FloatingActionButton(
        onPressed: () async{
        // Buka halaman tambah pesanan, lalu setelah kembali
        // daftarnya dimuat ulang supaya pesanan baru langsung muncul
        await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const TambahPesananPage()
        ),
        );
        _muatPesanan();
      },
      backgroundColor: const Color(0xFFF48FB1), // pink lembut
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  // -----------------------------------------------------------
  // ISI HALAMAN
  // Memilih tampilan berdasarkan keadaan data:
  // masih loading, error, kosong, atau daftar pesanan.
  Widget _isiHalaman() {

    // Keadaan loading: data masih diambil dari database
    if (sedangMemuat) {
      return const Center(child: CircularProgressIndicator());
    }

    // Keadaan error: database gagal dibaca, ada tombol coba lagi
    if (pesanError != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(pesanError!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _muatPesanan,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

      // Keadaan kosong: belum ada pesanan tersimpan
    if (daftarPesanan.isEmpty) {
      return const Center(
        child: Text('Belum ada pesanan, yuk tambah pesanan pertama'),
      );
    }

    // Pesanan disaring berdasarkan kata kunci nama pelanggan
    // Huruf besar dan kecil dianggap sama supaya pencarian tidak kaku
    final hasilCari = daftarPesanan.where((pesanan) {
      return pesanan.namaPelanggan
          .toLowerCase()
          .contains(kataKunci.toLowerCase());
    }).toList();

    // Keadaan kosong hasil pencarian: nama yang dicari tidak ditemukan
    if (hasilCari.isEmpty) {
      return const Center(
        child: Text('Pesanan dengan nama itu tidak ditemukan'),
      );
    }

     // Keadaan normal: tampilkan daftar kartu pesanan
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: hasilCari.length,
            itemBuilder: (context, index) {

        // Kartu bisa diketuk untuk mengubah status pesanannya
        return GestureDetector(
          onTap: () => _pilihStatus(hasilCari[index]),
          child: _KartuPesanan(pesanan: hasilCari[index]),
        );
      },
    );
  }
}
//=============================================================
//kartu pesanan
class _KartuPesanan extends StatelessWidget {
  final Pesanan pesanan;
  const _KartuPesanan({required this.pesanan});

// Memilih warna label berdasarkan status cucian
Color _warnaStatusCucian(String status) {
  switch (status) {
   case 'Dicuci':
        return Colors.blue;
      case 'Selesai':
        return Colors.green;
      case 'Diambil':
        return Colors.purple;
      default: // Diterima
        return Colors.grey;
    }
  }

  // Memformat angka rupiah sederhana, contoh: 28000 menjadi Rp28.000.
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
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

             // Baris nama pelanggan dan total bayar.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  pesanan.namaPelanggan,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _formatRupiah(pesanan.totalBayar),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7B1FA2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),

            // Layanan dan berat cucian
            Text('${pesanan.layanan} - ${pesanan.beratKg} kg'),

            // Catatan isi cucian, biar tidak tertukar dengan pelanggan lain
            const SizedBox(height: 4),
            Text(
              'Isi: ${pesanan.catatanIsi}',
              style: TextStyle(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 12),

            // Dua label status: status cucian dan status pembayaran
            Row(
              children: [
                _LabelStatus(
                  teks: pesanan.statusCucian,
                  warna: _warnaStatusCucian(pesanan.statusCucian),
                ),
                const SizedBox(width: 8),
                _LabelStatus(
                  teks: pesanan.statusBayar,
                  warna: pesanan.statusBayar == 'Lunas'
                      ? Colors.green
                      : Colors.red,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
//=============================================================
// LABEL STATUS KECIL BERWARNA
// Dipakai untuk status cucian dan status pembayaran
class _LabelStatus extends StatelessWidget {
  final String teks;
  final Color warna;

  const _LabelStatus({required this.teks, required this.warna});

   @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(

        // Latar label memakai warna status yang dibuat transparan
        color: warna.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        teks,
        style: TextStyle(
          color: warna,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}