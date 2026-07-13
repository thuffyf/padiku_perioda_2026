import 'package:flutter/material.dart';

class RekomendasiScreen extends StatelessWidget {
  const RekomendasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Semua Rekomendasi',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildRekomendasiItem(
            'Gunakan Mulsa Jerami',
            'Menjaga kelembaban tanah dan menekan pertumbuhan gulma, sangat efektif untuk musim kemarau mendatang.',
            Icons.grass,
            const Color(0xFF0A5C34),
          ),
          const SizedBox(height: 12),
          _buildRekomendasiItem(
            'Hindari Pembakaran Jerami',
            'Pembakaran jerami dapat merusak struktur tanah. Sebaiknya jerami dijadikan kompos atau pakan ternak.',
            Icons.block,
            Colors.red,
          ),
          const SizedBox(height: 12),
          _buildRekomendasiItem(
            'Teknik Pengairan Berselang (AWD)',
            'Menghemat air hingga 30% dan mengurangi emisi gas metana tanpa menurunkan hasil panen.',
            Icons.water_drop_rounded,
            Colors.blue,
          ),
          const SizedBox(height: 12),
          _buildRekomendasiItem(
            'Pemilihan Varietas Tahan Kering',
            'Gunakan varietas Inpari 38 atau Inpari 42 untuk antisipasi El Nino bulan depan.',
            Icons.eco_rounded,
            Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildRekomendasiItem(
    String title,
    String desc,
    IconData icon,
    Color iconColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () {},
                  child: Row(
                    children: [
                      Text(
                        'Baca Selengkapnya',
                        style: TextStyle(
                          color: iconColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_forward_rounded, color: iconColor, size: 14),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
