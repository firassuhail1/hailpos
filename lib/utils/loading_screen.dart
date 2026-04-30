import 'package:flutter/material.dart';
import 'dart:async'; // Import untuk menggunakan Timer

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  String _baseText = "Loading";
  String _dots = "";
  int _dotCount = 0;
  Timer? _timer; // Gunakan Timer? agar bisa null

  @override
  void initState() {
    super.initState();
    _startLoadingAnimation();
  }

  void _startLoadingAnimation() {
    // Mengatur timer untuk memperbarui titik setiap 500 milidetik (0.5 detik)
    _timer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      // Pastikan widget masih mounted sebelum memanggil setState
      if (!mounted) {
        _timer?.cancel(); // Batalkan timer jika widget sudah tidak mounted
        return;
      }

      setState(() {
        _dotCount = (_dotCount + 1) % 4; // Berulang dari 0 ke 3
        _dots = "." * _dotCount; // Membuat string titik
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // Pastikan timer dibatalkan saat widget di-dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.shopping_bag_outlined,
              size: 86,
            ),
            const SizedBox(height: 16), // Tambahkan sedikit jarak
            Text(
              '$_baseText$_dots', // Gabungkan teks dasar dengan titik
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 24,
                color: Colors.black87, // Tambahkan warna teks
              ),
            ),
          ],
        ),
      ),
    );
  }
}
