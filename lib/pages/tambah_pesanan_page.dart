import 'package:flutter/material.dart';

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
String? layananTerpilih;
final TextEditingController beratController = TextEditingController();
final TextEditingController catatanController = TextEditingController();

// menghitung total ayar otomatis
int get totalBayar {
    final harga = daftarLayanan[layananTerpilih] ?? 0;
    final berat = double.tryParse(beratController.text) ?? 0;
    return (berat * harga).round();
  }