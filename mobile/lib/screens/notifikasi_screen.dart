import 'package:flutter/material.dart';

class NotifikasiScreen extends StatelessWidget {
  const NotifikasiScreen({super.key});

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
          'Semua Notifikasi',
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
          _buildNotificationItem(
            'Jadwal Pemupukan',
            'Waktunya memberikan pupuk urea pada lahan A.',
            'Baru saja',
            Icons.eco_rounded,
            const Color(0xFF0A5C34),
            isUnread: true,
          ),
          const SizedBox(height: 12),
          _buildNotificationItem(
            'Peringatan Cuaca',
            'Hujan lebat diprediksi sore ini. Tunda penyemprotan hama.',
            '2 jam lalu',
            Icons.cloud_rounded,
            Colors.orange,
            isUnread: true,
          ),
          const SizedBox(height: 12),
          _buildNotificationItem(
            'Subsidi Pupuk Tersedia',
            'Kuota pupuk subsidi Anda bulan ini sudah dapat diambil.',
            'Kemarin',
            Icons.inventory_2_rounded,
            Colors.blue,
          ),
          const SizedBox(height: 12),
          _buildNotificationItem(
            'Laporan Hama Selesai',
            'Laporan serangan wereng Anda telah ditindaklanjuti oleh petugas.',
            '2 hari lalu',
            Icons.check_circle_rounded,
            Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(
    String title,
    String desc,
    String time,
    IconData icon,
    Color iconColor, {
    bool isUnread = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUnread ? const Color(0xFFE7F4E8) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnread ? const Color(0xFF0A5C34).withOpacity(0.3) : Colors.grey.shade200,
          width: 1.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontWeight: isUnread ? FontWeight.bold : FontWeight.w600,
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    Text(
                      time,
                      style: TextStyle(
                        fontSize: 12,
                        color: isUnread ? const Color(0xFF0A5C34) : Colors.black54,
                        fontWeight: isUnread ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                    height: 1.4,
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
