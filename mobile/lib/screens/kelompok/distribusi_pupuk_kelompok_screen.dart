import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

class DistribusiPupukKelompokScreen extends StatelessWidget {
  const DistribusiPupukKelompokScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Distribusi Pupuk'),
        backgroundColor: AppColors.riceGreen,
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text('Halaman Distribusi Pupuk', style: TextStyle(fontSize: 16)),
      ),
    );
  }
}
