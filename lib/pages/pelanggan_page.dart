import 'package:flutter/material.dart';

//warna
const warnaUngu = Color(0xFF653DA7);
const warnaPink = Color(0xFFA43073);
const warnaUnguMuda = Color(0xFFEBDCFF);
const warnaPinkMuda = Color(0xFFFFD8E7);

class PelangganPage extends StatefulWidget{
  const PelangganPage({super.key});

  @override
  State<PelangganPage> createState() => _PelangganPageState();
}

class _PelangganPageState extends State<PelangganPage>{
  //kata yang diketik di kolom pencarian
  String kataKunci = '';

  //Data pelanggan contoh, nanti diganti dari database
  final List<Map<String, String>> daftarPelanggan = [
    {
    'nama' : 'Syakila',
    'noHp' : '085860126459',
    'alamat' : 'Jl. Anggrek No.10',
    },
    {
      'nama' : 'Cinta',
      'noHp' : '085559117036',
      'alamat' : 'Jl. Melati No.7',
    }
  ];

  @override
  Widget build(BuildContext context)
  {
    //pelanggan yang namanya cocok sama kata pencarian
    final hasilCari = daftarPelanggan.where((pelanggan){
      return pelanggan['nama']!
      .toLowerCase()
      .contains(kataKunci.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,

      //bagian atas: tombol kembali dan judul halaman
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: warnaUngu,
        elevation: 0,
        title: const Text('Data Pelanggan', style: TextStyle(fontWeight: FontWeight.bold),
      ),
    ),

    //Isi halaman
    body: Padding(padding: const EdgeInsets.all(20),
    child: Column(
      children: [
        //kolom pencarian pelanggan
        TextField(
          decoration: InputDecoration(
            hintText: 'Cari Pelanggan',
            prefixIcon: const Icon(Icons.search, color: warnaUngu),
            filled: true,
            fillColor: const Color(0xFFF9F1FB),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),

          onChanged: (nilai){
            setState(() {
              kataKunci = nilai;
            });
          },
        ),

        const SizedBox(height: 20),

        //daftar kartu pelanggan
        Expanded(child: hasilCari.isEmpty? const Center(
          child: Text('Pelanggan tidak ditemukan'),
        )
        : ListView.builder(
          itemCount: hasilCari.length,
          itemBuilder: (context, index) {
            final pelanggan = hasilCari[index];

            //satu kartu pelanggan
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: const Color(0xFFF9F1FB),
              borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  //lingkaran ikon orang
                  const CircleAvatar(
                    backgroundColor: warnaUnguMuda,
                    child: Icon(Icons.person,
                    color: warnaUngu,
                    ),
                  ),
                  const SizedBox(width: 16),
                  //Nama, nomor HP, alamat pelanggan
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text(pelanggan['nama']!,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(pelanggan['noHp']!),
                  Text(pelanggan['alamat']!,

                  style: const TextStyle(
                    color: Colors.black54,
                  ),
                  ),
                    ],
                  ),
                  ),

                  //tombol ubah pelanggan
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.edit,
                    color: warnaUngu,
                    ),
                  ),
                  //Tombol hapus pelanggan
                  IconButton(onPressed: () {},
                  icon: const Icon(
                    Icons.delete,
                    color: warnaPink,
                  ),
                  ),
      ],
              ),
              );
  },
  ),
            ),
      ],
    ),
    ),

    //tombol tambah pelanggan di pojok kanan bawah
    floatingActionButton:  FloatingActionButton(onPressed: () {},
    backgroundColor: warnaPink,
    foregroundColor: Colors.white,
    child: const Icon(Icons.add),
    ),

    );
    }
  }