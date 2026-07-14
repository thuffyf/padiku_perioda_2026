import 'package:flutter/material.dart';
import 'beranda_kelompok_screen.dart';
import 'distribusi_pupuk_kelompok_screen.dart';
import 'data_petani_kelompok_screen.dart';
import 'data_lahan_kelompok_screen.dart';
import '../dashboard_screen.dart' show MenuModule;

class KelompokDashboardScreen extends StatefulWidget {
  final int initialIndex;

  const KelompokDashboardScreen({super.key, this.initialIndex = 0});

  @override
  State<KelompokDashboardScreen> createState() => _KelompokDashboardScreenState();
}

class _KelompokDashboardScreenState extends State<KelompokDashboardScreen> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  List<Widget> get _screens => [
    const BerandaKelompokScreen(),
    const DistribusiPupukKelompokScreen(),
    const DataPetaniKelompokScreen(),
    const DataLahanKelompokScreen(),
    const MenuModule(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        height: 76,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.shade200, width: 1.0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(Icons.home_rounded, 'Beranda', 0),
            _buildNavItem(Icons.local_shipping_rounded, 'Distribusi', 1),
            _buildNavItem(Icons.groups_rounded, 'Petani', 2),
            _buildNavItem(Icons.landscape_rounded, 'Lahan', 3),
            _buildNavItem(Icons.person_outline_rounded, 'Akun', 4),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 68,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFE7F4E8)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                color: isSelected
                    ? const Color(0xFF0A5C34)
                    : Colors.grey.shade500,
                size: 24,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: isSelected
                    ? const Color(0xFF0A5C34)
                    : Colors.grey.shade500,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
