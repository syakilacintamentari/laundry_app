import 'package:flutter/material.dart';
// Halaman tujuan ke menu Pelanggan
import 'pelanggan_page.dart';
//halaman tujuan ke menu layanan
import 'layanan_page.dart';
// Halaman tujuan ke menu Pesanan dan Rekap
import 'daftar_pesanan_page.dart';
import 'rekap_page.dart';
// Halaman tujuan setelah logout
import 'login_page.dart';

//warna
const warnaUngu = Color(0xFF653DA7);
const warnaPink = Color(0xFFA43073);
const warnaUnguMuda = Color(0xFFEBDCFF);
const warnaPinkMuda = Color(0xFFFFD8E7);
const warnaKartuUngu = Color(0xFFF9F1FB);
const warnaKartuPink = Color(0xFFFFF1F7);

class BerandaPage extends StatelessWidget{
  const BerandaPage({super.key});

  @override
  Widget build(BuildContext context)
  {
    return Scaffold(
      backgroundColor: Colors.white,

      //isi halaman bisa digeser ke bawah kalau layarnya kecil
      body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //bagian header: ikon, tulisan LaundryKu, label admin
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: warnaUnguMuda,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.local_laundry_service,
                    color: warnaUngu,
                  ),
                ),
                const SizedBox(width: 12),
                const Text('Laundryku',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: warnaUngu,
                ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: warnaPinkMuda,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text('Admin', style: TextStyle(color: warnaPink),
                  ),
                ),

                                const SizedBox(width: 8),
                // Tombol logout, kembali ke halaman Login
                IconButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.logout, color: warnaPink),
                  tooltip: 'Logout',
                ),
              ],
            ),
            const SizedBox(height: 28),

            //kartu halo, admin
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: warnaUnguMuda,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Halo, Admin!',
                  style: TextStyle(
                    fontSize: 28, fontWeight: FontWeight.bold,
                    color: Color(0xFF3F0F81),
                  ),
                  ),
                  SizedBox(height: 10),
                  Text('Pilih menu di bawah untuk mengelola usaha laundry hari ini.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF3F0F81),
                  ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            //judul menu utama
            const Text('Menu Utama',
            style: TextStyle(fontSize: 20,
            fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            //baris menu pertama: pelanggan dan layanan
            Row(children: [
              Expanded(
                child: _menuKartu(
                  ikon: Icons.people,
                  judul: 'Pelanggan',
                  keterangan: 'Data pelanggan',
                  warnaKartu: warnaKartuUngu,
                  warnaKotakIkon: warnaUnguMuda,
                  warnaIkon: warnaUngu,
                  //klik menu pelanggan pindah ke halaman pelanggan
                  onTap:() {
                    Navigator.push(
                      context, MaterialPageRoute(
                        builder: (
                          context)=> 
                          const PelangganPage(),
                          ),
                          );
                  },
                ),
                ),
                const SizedBox(width: 16),
                Expanded(child: _menuKartu(
                  ikon: Icons.local_laundry_service,
                  judul: 'Layanan',
                  keterangan: 'Daftar harga',
                  warnaKartu: warnaKartuPink,
                  warnaKotakIkon: warnaPinkMuda,
                  warnaIkon: warnaPink,
                  //klik menu layanan pindah ke halaman layanan
                  onTap:() {
                    Navigator.push(context, MaterialPageRoute(builder: (context)=> const LayananPage(),
                    ),
                    );
                  },
                ),
                ),
            ],
            ),
            const SizedBox(height: 16),

            //Baris menu kedua: pesanan dan Cari Pesanan
            Row(
              children: [
                Expanded(child: _menuKartu(
                  ikon: Icons.receipt_long,
                  judul: 'Pesanan',
                  keterangan: 'Kelola cucian',
                  warnaKartu: warnaKartuUngu,
                  warnaKotakIkon: warnaUnguMuda,
                  warnaIkon: warnaUngu,
                  onTap: (){

                    // Klik menu Pesanan pindah ke halaman Daftar Pesanan
                    Navigator.push(
                    context,
                    MaterialPageRoute(
                    builder: (context)=> const DaftarPesananPage(),
                    ),
                  );
                },
                ),
                ),
                const SizedBox(width: 16),
                Expanded(child: _menuKartu(
                  ikon: Icons.search,
                  judul: 'Cari Pesanan',
                  keterangan: 'Cek status',
                  warnaKartu: warnaKartuPink,
                  warnaKotakIkon: warnaPinkMuda,
                  warnaIkon: warnaPink,
                  onTap: () {

                     // Klik menu Pesanan pindah ke halaman Daftar Pesanan
                    Navigator.push(
                    context,
                    MaterialPageRoute(
                    builder: (context)=> const DaftarPesananPage(),
                    ),
                  );
                  },
                ),
                ),
              ],
            ),

            const SizedBox(height: 16),
            //kartu rekap yang lebar di bawah
            InkWell(
              onTap:() {

                // Klik menu Rekap pindah ke halaman Rekap
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context)=> const RekapPage(),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(24),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: warnaPinkMuda,
                borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.bar_chart,
                      color: warnaPink,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Rekap',
                        style: TextStyle(fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF620040),
                        ),
                        ),
                        SizedBox(height: 4),
                        Text('Lihat pendapatan & tagihan',
                        style: TextStyle(color: Color(0xFF620040)),
                        ),
                      ],
                    ),
                    ),
                    const Icon(Icons.chevron_right,
                    color: Color(0xFF620040),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      ),
      );
    }
//bagian yang buat kartu menu, di pakai untuk 4 menu yang di atas
Widget _menuKartu({
  required IconData ikon,
  required String judul,
  required String keterangan,
  required Color warnaKartu,
  required Color warnaKotakIkon,
  required Color warnaIkon,
  required VoidCallback onTap,

}){
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(24),
    child: Container(
      height: 150,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: warnaKartu,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //kotak ikon di dalam kartu menu
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: warnaKotakIkon,
              borderRadius: BorderRadius.circular(16),
            ),

            child: Icon(ikon, color: warnaIkon),
          ),
          const Spacer(),

          //judul menu, contohnya pelanggan
          Text(judul, style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
          ),
          const SizedBox(height: 4),

          //keterangan kecil di bawah judul menu
          Text(keterangan, style: const TextStyle(color: Colors.black54),
          ),
        ],
      ),
    ),
  );
}
}
