import 'package:flutter/material.dart';
import '../database/database_helper.dart';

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

  //Daftar pelanggan dari data base
  List<Map<String, dynamic>> daftarPelanggan = [];

  //penanda halaman masih mengambil data
  bool lagiMemuat = true;

  @override
  void initState(){
    super.initState();
    //ambil data pelanggan begitu halaman dibuka
    ambilDataPelanggan();
  }

  //mengambil semua pelanggan dari database
  Future<void> ambilDataPelanggan() async{
    final data = await DatabaseHelper.instance.ambilSemuaPelanggan();
    setState(() {
        daftarPelanggan = data;
        lagiMemuat = false;
    });
  }

  //Form tambah atau ubah pelanggan
  //Kalau pelanggan kosong artinya tambah baru
  //Kalau ada isinya artinya ubah data lama
  void tampilkanFormPelanggan({Map<String, dynamic>? pelanggan}) {
    final namaController =
        TextEditingController(text: pelanggan?['nama'] ?? '');
    final noHpController =
        TextEditingController(text: pelanggan?['noHp'] ?? '');
    final alamatController =
        TextEditingController(text: pelanggan?['alamat'] ?? '');

        showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(

          //Judul form
          title: Text(
            pelanggan == null ? 'Tambah Pelanggan' : 'Ubah Pelanggan',
          ),

          //Isi form: nama, nomor HP, alamat
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: namaController,
                decoration: const InputDecoration(labelText: 'Nama'),
              ),
              TextField(
                controller: noHpController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Nomor HP'),
              ),
              TextField(
                controller: alamatController,
                decoration: const InputDecoration(labelText: 'Alamat'),
              ),
            ],
          ),

          actions: [
            //Tombol batal
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),

             //Tombol simpan
            ElevatedButton(
              onPressed: () async {

                 //Nama dan nomor HP wajib diisi
                if (namaController.text.trim().isEmpty ||
                    noHpController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Nama dan nomor HP wajib diisi'),
                    ),

                     );
                  return;
                }

                final data = {
                  'nama': namaController.text.trim(),
                  'noHp': noHpController.text.trim(),
                  'alamat': alamatController.text.trim(),
                };

                 if (pelanggan == null) {

                  //Simpan pelanggan baru ke database
                  await DatabaseHelper.instance.tambahPelanggan(data);
                } else {

                  //Ubah pelanggan lama di database
                  await DatabaseHelper.instance
                      .ubahPelanggan(pelanggan['id'] as int, data);
                }

                if (context.mounted) Navigator.pop(context);

                //Ambil ulang data supaya daftar langsung berubah
                ambilDataPelanggan();
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  //Konfirmasi sebelum menghapus pelanggan
  void konfirmasiHapusPelanggan(Map<String, dynamic> pelanggan) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Pelanggan'),
          content: Text('Hapus pelanggan ${pelanggan['nama']}?'),
          actions: [

            //Tombol batal
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),

            //Tombol hapus
            ElevatedButton(
              onPressed: () async {
                await DatabaseHelper.instance
                    .hapusPelanggan(pelanggan['id'] as int);
                if (context.mounted) Navigator.pop(context);
                ambilDataPelanggan();
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context)
  {
    //pelanggan yang namanya cocok sama kata pencarian
    final hasilCari = daftarPelanggan.where((pelanggan){
      return pelanggan['nama'].toString()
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
                    children: [Text(pelanggan['nama'].toString(),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(pelanggan['noHp'].toString()),
                  Text(pelanggan['alamat'].toString(),

                  style: const TextStyle(
                    color: Colors.black54,
                  ),
                  ),
                    ],
                  ),
                  ),

                  //tombol ubah pelanggan
                  IconButton(
                  onPressed: () {
                  tampilkanFormPelanggan(pelanggan: pelanggan);
                    },
                    icon: const Icon(Icons.edit,
                    color: warnaUngu,
                    ),
                  ),

                  //Tombol hapus pelanggan
                  IconButton(onPressed: () {
                  konfirmasiHapusPelanggan(pelanggan);
                  },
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
    
    floatingActionButton:  FloatingActionButton(onPressed: () {
      tampilkanFormPelanggan();
    },
    backgroundColor: warnaPink,
    foregroundColor: Colors.white,
    child: const Icon(Icons.add),
    ),

    );
    }
  }