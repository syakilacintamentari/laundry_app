import 'package:flutter/material.dart';

class BerandaPage extends StatelessWidget{
  const BerandaPage({super.key});

  @override
  Widget build(BuildContext context)
  {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda'),
        backgroundColor: const Color(0xFF7B2FF7),
        foregroundColor: Colors.white,
      ),
      
      body: Padding(padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Halo, Admin',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          _menu(Icons.people, 'Pelanggan'),
          _menu(Icons.local_laundry_service, 'Layanan'),
          _menu(Icons.receipt_long, 'Pesanan'),
          _menu(Icons.search, 'Cari Pesanan'),
          _menu(Icons.bar_chart, 'Rekap'),
        ],
      ),
      ),
    );
  }
//menu jadi kotak ungu muda membulat, lingkaran pink isi ikon, sama judul menu di samping
  Widget _menu(IconData ikon, String judul){
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E8FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFF72585),
            child: Icon(ikon, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Text(judul, style: const TextStyle(fontSize: 18)),
        ],
      ),
    );
  }
  }
