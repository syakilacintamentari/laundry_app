import 'package:flutter/material.dart';
import 'beranda_page.dart';

class LoginPage extends StatefulWidget{
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() =>
  _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
{
  //pembaca isi kolom username dan password
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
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
              //username dan password wajib diisi
              if (usernameController.text.trim().isEmpty || passwordController.text.trim().isEmpty){
                ScaffoldMessenger.of( context).showSnackBar(const SnackBar(content: Text('Username dan password wajib diisi'),
                ),
                );
                return;
              }

              //akun demo untuk masuk sebagai admin
              if(usernameController.text.trim()=='admin'&& passwordController.text=='admin123'){
                //pindah ke beranda, halaman login ditutup
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=> const BerandaPage(),
                ),
                );
              }else{
                ScaffoldMessenger.of( context).showSnackBar(const SnackBar(content: Text('Username atau password salah'),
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