import 'package:flutter/material.dart';
import '../database/database_helper.dart';

//warna
const warnaUngu = Color(0xFF653DA7);
const warnaPink = Color(0xFFA43073);
const warnaUnguMuda = Color(0xFFEBDCFF);
const warnaPinkMuda = Color(0xFFFFD8E7);

class LayananPage extends StatefulWidget{
  const LayananPage({super.key});

  @override
  State<LayananPage> createState() => _LayananPageState();

}
class _LayananPageState extends State<LayananPage>
{
  //kata yang di ketik di kolom pencarian
  String KataKunci ='';
  bool lagiMemuat = true;

   //Daftar layanan dari database
  List<Map<String, dynamic>> daftarLayanan = [];

  @override
  void initState() {
    super.initState();
    //Ambil data layanan begitu halaman dibuka
    ambilDataLayanan();
  }
  //Mengambil semua layanan dari database
  Future<void> ambilDataLayanan() async {
    final data = await DatabaseHelper.instance.ambilSemuaLayanan();
    setState(() {
      daftarLayanan = data;
      lagiMemuat = false;
    });
  }
  
   //Form tambah atau ubah layanan
  //Kalau layanan kosong artinya tambah baru
  //Kalau ada isinya artinya ubah data lama
  void tampilkanFormLayanan({Map<String, dynamic>? layanan}) {
    final namaController =
        TextEditingController(text: layanan?['namaLayanan'] ?? '');
    final hargaController = TextEditingController(
        text: layanan == null ? '' : layanan['hargaPerKg'].toString());
    final estimasiController =
        TextEditingController(text: layanan?['estimasiSelesai'] ?? '');
        showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          //Judul form
          title: Text(
            layanan == null ? 'Tambah Layanan' : 'Ubah Layanan',
          ),

           //Isi form: nama layanan, harga per kg, estimasi selesai
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: namaController,
                decoration: const InputDecoration(labelText: 'Nama Layanan'),
              ),
              TextField(
                controller: hargaController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Harga per Kg'),
              ),
              TextField(
                controller: estimasiController,
                decoration:
                    const InputDecoration(labelText: 'Estimasi Selesai'),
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
                //Nama layanan dan harga wajib diisi
                final harga = int.tryParse(hargaController.text.trim());
                if (namaController.text.trim().isEmpty || harga == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content:
                          Text('Nama layanan dan harga wajib diisi angka'),
                    ),
                     );
                  return;
                }

                final data = {
                  'namaLayanan': namaController.text.trim(),
                  'hargaPerKg': harga,
                  'estimasiSelesai': estimasiController.text.trim(),
                };
               if (layanan == null) {
                  //Simpan layanan baru ke database
                  await DatabaseHelper.instance.tambahLayanan(data);
                } else {
                  //Ubah layanan lama di database
                  await DatabaseHelper.instance
                      .ubahLayanan(layanan['id'] as int, data);
                }

                if (context.mounted) Navigator.pop(context);
                //Ambil ulang data supaya daftar langsung berubah
                ambilDataLayanan();
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  //Konfirmasi sebelum menghapus layanan
  void konfirmasiHapusLayanan(Map<String, dynamic> layanan) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Layanan'),
          content: Text('Hapus layanan ${layanan['namaLayanan']}?'),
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
                    .hapusLayanan(layanan['id'] as int);
                if (context.mounted) Navigator.pop(context);
                ambilDataLayanan();
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

    @override
  Widget build(BuildContext context){
    //layanan yang namanya cocok dengan kata pencarian
    final hasilCari = daftarLayanan.where((layanan)
    {
      return layanan['namaLayanan'].toString()
      .toLowerCase()
      .contains(KataKunci.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,

      //bagian atas: tombol kembali dan judul halaman
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: warnaUngu,
        elevation: 0,
        title: const Text(
          'Data Layanan',
          style: TextStyle(fontWeight: FontWeight.bold),
      ),
      ),

      //Isi halaman
      body: Padding(padding: const EdgeInsetsGeometry.all(20),
      child: Column(
        children: [
          //kolom pencarian layanan
          TextField(
            decoration: InputDecoration(
              hintText: 'Cari Layanan',
              prefixIcon: const Icon(Icons.search, color: warnaPink),
              filled: true,
              fillColor: const Color(0xFFFFF1F7),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (nilai){
              setState(() {
                KataKunci = nilai;
              });
            },
          ),
          const SizedBox(height: 20),
          //daftar kartu layanan
          Expanded(child: hasilCari.isEmpty? const Center(
            child: Text('Layanan tidak ditemukan'),
          )
          : ListView.builder(itemCount: hasilCari.length,
          itemBuilder: (context, index) {
            final layanan = hasilCari[index];

            //satu kartu layanan
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1F7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  //lingkaran ikon mesin cuci
                  const CircleAvatar(
                    backgroundColor: warnaPinkMuda,
                    child: Icon(Icons.local_laundry_service, color: warnaPink,
                    ),
                  ),
                  const SizedBox(width: 16),
                  //nama layanan, harga, dan estimasi selesai
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(layanan['namaLayanan'].toString(), style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                      ),
                      const SizedBox(height: 4),
                      Text('Rp${layanan['hargaPerKg']}/kg', style: const TextStyle(
                        color: warnaPink,
                        fontWeight: FontWeight.bold,
                      ),
                      ),
                      Text((layanan['estimasiSelesai']??'').toString(), style: TextStyle(color: Colors.black54,
                      ),
                      ),
                    ],
                  ),
                  ),

                  //tombol ubah layanan
                  IconButton(onPressed: () {tampilkanFormLayanan(layanan: layanan);
                  },
                  icon: const Icon(Icons.edit,
                  color: warnaUngu,
                  ),
                  ),

                  //tombol hapus layanan
                  IconButton(onPressed: () {
                    konfirmasiHapusLayanan(layanan);
                  }, icon: const Icon(Icons.delete, color: warnaPink,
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

      //tombol tambah layanan di pojok kanan bawah
      floatingActionButton: FloatingActionButton(
        onPressed: () {tampilkanFormLayanan();
        }, 
        backgroundColor: warnaPink,
      foregroundColor: Colors.white,
      child: const Icon(Icons.add),
      ),
    );
  }
}
