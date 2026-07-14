import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

class DataPetaniKelompokScreen extends StatelessWidget {
  const DataPetaniKelompokScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Petani'),
        backgroundColor: AppColors.riceGreen,
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text('Halaman Data Petani', style: TextStyle(fontSize: 16)),
      ),
    );
  }
}
