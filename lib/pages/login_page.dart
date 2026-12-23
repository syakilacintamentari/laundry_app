import 'package:flutter/material.dart';
// Halaman tujuan setelah login berhasil
import 'beranda_page.dart';

class LoginPage extends StatefulWidget{
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() =>
  _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
{
    // Penampung tulisan username dan password yang diketik pengguna
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: const Text('LaundryKu'),
        backgroundColor: const Color(0xFF7B2FF7),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('LaundryKu',
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF7B2FF7),
            ),
            ),
            const Text('Kelola laundry jadi mudah'),
            const SizedBox(height: 24),
            TextField(

              // Tulisan username diambil dari controller ini
              controller: usernameController,
              decoration: InputDecoration(
                hintText: 'Username',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(

              // Tulisan password diambil dari controller ini
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(
                hintText: 'Password',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
            child: ElevatedButton(onPressed: () {
              // Ambil tulisan username dan password dari controller
              final username = usernameController.text;
              final password = passwordController.text;

               // Kalau kolom masih kosong, tampilkan pesan
              if (username.isEmpty || password.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Isi username dan password dulu ya')),
                );
                return;
              }

              // Cek apakah username dan password sesuai
              if (username == 'admin' && password == 'admin') {

                // Jika sesuai, pindah ke halaman BerandaPage
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const BerandaPage()),
                );
              } else {

                // Jika tidak sesuai, tampilkan pesan error
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Login Gagal'),
                    content: const Text('Username atau password salah.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('OK'),
                      ),
                    ],
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom( backgroundColor: const Color(0xFFF72585),
            foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            
            child: const Text('Masuk'),
            ),
        ),
          ],
        ),
    ),
    );
  }
}