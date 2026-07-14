import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

class BerandaKelompokScreen extends StatelessWidget {
  const BerandaKelompokScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda Kelompok Tani'),
        backgroundColor: AppColors.riceGreen,
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text('Halaman Beranda Kelompok Tani', style: TextStyle(fontSize: 16)),
      ),
    );
  }
}
