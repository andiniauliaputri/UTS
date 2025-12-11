import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';
import 'main_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final ApiService apiService = ApiService();
  final DatabaseService databaseService = DatabaseService();
  bool isLoading = false;

  Future<void> handleLogin() async {
    // Mengecek apakah email dan password diisi
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email dan password harus diisi')),
      );
      return;
    }

    // Set loading true untuk memberi tahu pengguna sedang login
    setState(() {
      isLoading = true;
    });

    try {
      // Verifikasi login menggunakan database lokal
      final user = await databaseService.verifyLogin(
        emailController.text,
        passwordController.text,
      );

      // Jika halaman ini masih valid setelah login, kita lanjutkan
      if (!mounted) return;

      if (user != null) {
        // Setelah login sukses, pindah ke halaman utama (MainPage) dan pass user ke halaman tersebut
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => MainPage(user: user), // Pass user ke halaman MainPage
          ),
        );
      } else {
        // Menampilkan snackbar jika login gagal
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Login gagal! Email atau password salah')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      // Menampilkan error jika terjadi masalah saat login
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      // Set loading ke false setelah proses selesai
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 80),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const Icon(Icons.nightlight_round, size: 80, color: Colors.black),
            const SizedBox(height: 10),
            const Text("SUJUD TIME",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
            const SizedBox(height: 60),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(hintText: 'Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(hintText: 'Password'),
            ),
            const SizedBox(height: 10),
            const Align(
              alignment: Alignment.centerRight,
              child: Text("forget password?", style: TextStyle(fontSize: 12)),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple.shade400,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 14),
              ),
              onPressed: isLoading ? null : handleLogin, // Memanggil handleLogin saat tombol ditekan
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text("Login", style: TextStyle(color: Colors.white)),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () {
                // Pindah ke halaman Register jika pengguna belum punya akun
                Navigator.push(
                    context, MaterialPageRoute(builder: (_) => const RegisterPage()));
              },
              child: const Text("Don't have an account? Register",
                  style: TextStyle(color: Colors.black)),
            )
          ],
        ),
      ),
    );
  }
}
