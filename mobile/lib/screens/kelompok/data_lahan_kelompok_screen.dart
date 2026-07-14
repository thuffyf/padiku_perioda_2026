import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

class DataLahanKelompokScreen extends StatelessWidget {
  const DataLahanKelompokScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pendataan Lahan'),
        backgroundColor: AppColors.riceGreen,
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text('Halaman Pendataan Lahan', style: TextStyle(fontSize: 16)),
      ),
    );
  }
}
