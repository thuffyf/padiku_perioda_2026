import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../utils/app_colors.dart';
import '../utils/routes.dart';
import '../utils/api_service.dart';
import '../utils/weather_service.dart';
import 'harga_gabah_screen.dart';
import 'notifikasi_screen.dart';
import 'rekomendasi_screen.dart';
import 'jadwal_tanam/kalender_tanam_screen.dart';
import '../data/karawang_wilayah.dart';

class DashboardScreen extends StatefulWidget {
  final int initialIndex;

  const DashboardScreen({super.key, this.initialIndex = 0});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  List<Widget> get _screens => [
    const HomeDashboard(),
    const DataLahanModule(),
    const LaporHamaModule(),
    const KalenderTanamScreen(),
    const MenuModule(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      appBar: null,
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
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(Icons.home_rounded, 'Beranda', 0, context),
                  _buildNavItem(Icons.landscape_rounded, 'Lahan', 1, context),
                  const Spacer(),
                  _buildNavItem(Icons.calendar_month_rounded, 'Jadwal', 3, context),
                  _buildNavItem(Icons.person_outline_rounded, 'Akun', 4, context),
                ],
              ),
            ),
            Positioned(
              top: -24,
              left: MediaQuery.of(context).size.width / 2 - 34,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedIndex = 2; // Lapor
                  });
                },
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF0A5C34), Color(0xFF0A5C34)],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 5),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0A5C34).withOpacity(0.28),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.camera_alt_outlined,
                        color: Colors.white,
                        size: 32,
                      ),
                      if (_selectedIndex == 2)
                        Container(
                          margin: const EdgeInsets.only(top: 3),
                          width: 20,
                          height: 3,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 4,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  'Lapor',
                  style: TextStyle(
                    fontSize: 11,
                    color: _selectedIndex == 2
                        ? const Color(0xFF0A5C34)
                        : Colors.grey.shade500,
                    fontWeight: _selectedIndex == 2
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(
    IconData icon,
    String label,
    int index,
    BuildContext context,
  ) {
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

Widget _buildModernModuleLayout({
  Widget? appBar,
  required String title,
  required String subtitle,
  required IconData icon,
  required List<Widget> children,
  String? badge,
}) {
  return SafeArea(
    bottom: false,
    child: SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (appBar != null) appBar,
          _buildModernTopBanner(
            title: title,
            subtitle: subtitle,
            icon: icon,
            badge: badge,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _buildModernTopBanner({
  required String title,
  required String subtitle,
  required IconData icon,
  String? badge,
}) {
  return Container(
    margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
    width: double.infinity,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      image: const DecorationImage(
        image: AssetImage('assets/images/bg_db.png'),
        fit: BoxFit.cover,
      ),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF0A5C34).withOpacity(0.3),
          blurRadius: 16,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            const Color(0xFF0A5C34).withOpacity(0.9),
            const Color(0xFF0A5C34).withOpacity(0.65),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _buildSectionHeading(String title, String subtitle) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        subtitle,
        style: TextStyle(
          fontSize: 13,
          color: Colors.grey.shade600,
          height: 1.4,
        ),
      ),
    ],
  );
}

Widget _buildSoftCard({
  required Widget child,
  EdgeInsetsGeometry padding = const EdgeInsets.all(16),
  Color color = Colors.white,
  Border? border,
}) {
  return Container(
    padding: padding,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(16),
      border: border ?? Border.all(color: Colors.grey.shade200, width: 1.5),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.02),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: child,
  );
}

Widget _buildQuickInfoChip({
  required String label,
  required String value,
  required IconData icon,
  Color iconColor = AppColors.riceGreen,
}) {
  return Expanded(
    child: _buildSoftCard(
      padding: const EdgeInsets.all(14),
      color: const Color(0xFFF9FCF8),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _buildModernActionCard({
  required String title,
  required String subtitle,
  required IconData icon,
  required Color color,
  VoidCallback? onTap,
}) {
  return Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Ink(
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
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F8F1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.riceGreen,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _buildModernStatusTile({
  required String title,
  required String description,
  required IconData icon,
  required Color color,
  required bool isActive,
}) {
  return _buildSoftCard(
    padding: const EdgeInsets.all(14),
    color: isActive ? const Color(0xFFF6FBF4) : Colors.white,
    border: Border.all(
      color: isActive ? const Color(0xFFCEE9D0) : Colors.green.shade50,
      width: 1.2,
    ),
    child: Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: isActive ? color : color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: isActive ? Colors.white : color, size: 24),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isActive ? Colors.black87 : Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        Icon(
          isActive ? Icons.check_circle_rounded : Icons.schedule_rounded,
          color: isActive ? AppColors.riceGreen : Colors.grey.shade200,
          size: 20,
        ),
      ],
    ),
  );
}

String? _getPestAsset(String pest) {
  switch (pest) {
    case 'Wereng':
      return 'assets/images/wareng.png';
    case 'Walang Sangit':
      return 'assets/images/walang_sangit.png';
    case 'Belalang':
      return 'assets/images/belalang.png';
    case 'Ulat Grayak':
      return 'assets/images/ulat_grayak.png';
    case 'Penyakit Blas':
      return 'assets/images/blas.png';
    default:
      return null;
  }
}

Widget _buildModernPestCard({
  required String pest,
  required bool isSelected,
  required VoidCallback onTap,
}) {
  final assetPath = _getPestAsset(pest);

  return Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE7F4E8) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF0A5C34) : Colors.grey.shade200,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.riceGreen.withOpacity(0.14)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: assetPath != null
                    ? Padding(
                        padding: const EdgeInsets.all(6.0),
                        child: Image.asset(assetPath, fit: BoxFit.contain),
                      )
                    : Icon(
                        Icons.bug_report_rounded,
                        color: isSelected
                            ? AppColors.riceGreen
                            : Colors.grey.shade500,
                        size: 28,
                      ),
              ),
              const SizedBox(height: 12),
              Text(
                pest,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? AppColors.riceGreen : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _WelcomeBanner extends StatefulWidget {
  const _WelcomeBanner({Key? key}) : super(key: key);

  @override
  State<_WelcomeBanner> createState() => _WelcomeBannerState();
}

class _WelcomeBannerState extends State<_WelcomeBanner> {
  Map<String, dynamic>? _weatherData;
  bool _isLoadingWeather = true;
  String _userName = 'Petani';

  @override
  void initState() {
    super.initState();
    _fetchWeather();
    _fetchUserName();
  }

  Future<void> _fetchUserName() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('user_name');
    if (mounted && name != null) {
      setState(() {
        _userName = name;
      });
    }
  }

  Future<void> _fetchWeather() async {
    final data = await WeatherService.fetchWeather();
    if (mounted) {
      setState(() {
        _weatherData = data;
        _isLoadingWeather = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    String temp = '--';
    String desc = 'Memuat...';
    String locationName = 'Karawang';
    String tempMin = '--';
    String tempMax = '--';

    if (_weatherData != null) {
      temp = '${(_weatherData!['main']['temp'] as num).round()}°';
      tempMin = '${(_weatherData!['main']['temp_min'] as num).round()}°';
      tempMax = '${(_weatherData!['main']['temp_max'] as num).round()}°';
      desc = _weatherData!['weather'][0]['description'] ?? '';
      locationName = _weatherData!['name'] ?? 'Karawang';

      desc = desc.split(' ').map((str) => str.isNotEmpty ? '${str[0].toUpperCase()}${str.substring(1)}' : '').join(' ');
    } else if (!_isLoadingWeather) {
      desc = 'Gagal memuat';
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        image: const DecorationImage(
          image: AssetImage('assets/images/bg_db.png'),
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0A5C34).withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              const Color(0xFF0A5C34).withOpacity(0.9),
              const Color(0xFF0A5C34).withOpacity(0.65),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IntrinsicHeight(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch, // Memaksa kolom memiliki tinggi yang sama
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween, // Mendorong elemen ke atas dan bawah
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, color: Colors.white, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            locationName,
                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w400),
                          ),
                        ],
                      ),
                      Text(
                        temp,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 48,
                          fontWeight: FontWeight.w300,
                          height: 1.0,
                          letterSpacing: -2,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Icon(Icons.wb_sunny_rounded, color: Color(0xFFFFD54F), size: 28),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            desc,
                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$tempMin/$tempMax',
                            style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 12, fontWeight: FontWeight.w400),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 12),
            
            Text(
              'Selamat Datang,\n$_userName',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24, // Welcome text made larger
                fontWeight: FontWeight.bold,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Platform Digital Pertanian Kabupaten Karawang untuk monitoring lahan, produksi, petani, dan sistem peringatan dini.',
              textAlign: TextAlign.justify,
              style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 12, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key});

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  double _totalLahanAktif = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchLahan();
  }

  Future<void> _fetchLahan() async {
    final res = await ApiService.getPlantings();
    if (res['success'] && mounted) {
      final List<dynamic> data = res['data'];
      double total = 0;
      for (var p in data) {
        if (p['status'] != 'harvested') {
          total += double.tryParse(p['area_hectares'].toString()) ?? 0.0;
        }
      }
      setState(() {
        _totalLahanAktif = total;
        _isLoading = false;
      });
    } else if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWhiteAppBar(context),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  const _WelcomeBanner(),
                  const SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildTotalLahanCardModern(_totalLahanAktif, _isLoading)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildAmbilPupukCardModern(context),
                      ),
                    ],
                  ),
                  // _buildLineChartCard() dihapus karena grafik luas lahan kurang relevan untuk satu petani
                  const SizedBox(height: 24),
                  _buildCardWithHeader(
                    title: 'Musim Tanam',
                    subtitle: 'Informasi awal musim tanam Anda.',
                    child: _buildListTileCardInner(
                      'Status Lingkungan',
                      'Optimal',
                      'Mulai',
                      '12 Juli 2026',
                      Icons.eco_outlined,
                      const Color(0xFF0A5C34),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildCardWithHeader(
                    title: 'Notifikasi Penting',
                    actionText: 'Lihat Semua',
                    onActionTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const NotifikasiScreen()),
                      );
                    },
                    child: _buildNotificationsListInner(context),
                  ),
                  const SizedBox(height: 24),
                  _buildCardWithHeader(
                    title: 'Artikel Pertanian',
                    subtitle: 'Baca panduan terbaru untuk hasil optimal.',
                    actionText: 'Lihat Semua',
                    onActionTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const RekomendasiScreen()),
                      );
                    },
                    child: Column(
                      children: [
                        _buildOriginalRecommendationCardInner(
                          'Gunakan Mulsa Jerami',
                          'Menjaga kelembaban tanah dan menekan pertumbuhan gulma',
                          Icons.eco_outlined,
                          const Color(0xFF0A5C34),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(height: 1, color: Colors.black12),
                        ),
                        _buildOriginalRecommendationCardInner(
                          'Hindari Pembakaran Jerami',
                          'Jerami dapat dijadikan kompos',
                          Icons.remove_circle_outline,
                          Colors.red,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWhiteAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 0, 64, 33).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Image.asset('assets/images/logo_padi.png', height: 28),
              ),
              const SizedBox(width: 12),
              const Text(
                'PADIKU',
                style: TextStyle(
                  color: AppColors.riceGreen,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.history, color: Colors.grey.shade700),
                onPressed: () {},
              ),
              IconButton(
                icon: Icon(
                  Icons.notifications_none,
                  color: Colors.grey.shade700,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const NotifikasiScreen()),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }


  Widget _buildCardWithHeader({
    required String title,
    String? subtitle,
    String? actionText,
    VoidCallback? onActionTap,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              if (actionText != null)
                InkWell(
                  onTap: onActionTap,
                  child: Row(
                    children: [
                      Text(
                        actionText,
                        style: const TextStyle(
                          color: Color(0xFF0A5C34),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward, size: 16, color: Color(0xFF0A5C34)),
                    ],
                  ),
                ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black54,
              ),
            ),
          ],
          const SizedBox(height: 16),
          const Divider(height: 1, color: Colors.black12),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildTotalLahanCardModern(double totalLahanAktif, bool isLoading) {
    return Container(
      height: 156, // Disesuaikan agar sejajar dengan 2 grid kecil di kanan (72 + 12 + 72 = 156)
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total Lahan\nAktif',
            style: TextStyle(fontSize: 14, color: Colors.black87, height: 1.3),
          ),
          const Spacer(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                isLoading ? '...' : totalLahanAktif.toStringAsFixed(totalLahanAktif.truncateToDouble() == totalLahanAktif ? 0 : 2),
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: AppColors.riceGreen,
                ),
              ),
              SizedBox(width: 4),
              Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text(
                  'Ha',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black54,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAmbilPupukCardModern(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const PupukSubsidiModule()),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 156, // Sejajar dengan kartu Total Lahan di kiri
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.riceGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.qr_code_scanner, color: AppColors.riceGreen, size: 28),
            ),
            const Spacer(),
            const Text(
              'Ambil Pupuk',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSmallGridCard(
    String title1,
    String title2,
    IconData icon,
    Color iconColor, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 72, // Dinaikkan agar ada ruang untuk icon 24px
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10), // Samakan dengan card lain
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 24), // Ukuran icon 24px standar
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title1,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  title2,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          
        ],
      ),
      ),
    );
  }

  Widget _buildLineChartCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment
                .start, // Tambahkan ini agar saat teks turun baris, letaknya tetap rapi di atas
            children: [
              // 1. Bungkus Text dengan Expanded
              Expanded(
                child: const Text(
                  'Luas Lahan Aktif (Hektar)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),

              // 2. Tambahkan jarak aman
              const SizedBox(width: 12),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade200),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize
                      .min, // Pastikan Row dalam tombol ini seefisien mungkin
                  children: const [
                    Text(
                      '3 Tahun Terakhir',
                      style: TextStyle(fontSize: 12, color: Colors.black87),
                    ),
                    SizedBox(
                      width: 4,
                    ), // Jarak kecil antara teks dan ikon dropdown
                    Icon(Icons.keyboard_arrow_down, size: 16),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 140,
            width: double.infinity,
            child: CustomPaint(painter: LineChartPainter()),
          ),
        ],
      ),
    );
  }

  Widget _buildGridCard(
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F8F1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.shade100, width: 1.0),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 14, color: Colors.black54),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.chevron_right,
              size: 16,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildListTileCardInner(
    String title,
    String valueLeft,
    String labelRight,
    String valueRight,
    IconData icon,
    Color iconColor,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                valueLeft,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                if (labelRight == 'Karawang')
                  const Icon(Icons.location_on_outlined, size: 12, color: Colors.grey),
                Text(
                  labelRight,
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            ),
            Text(
              valueRight,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNotificationsListInner(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildNotificationRow(context, 'Pupuk susulan', '3 hari lagi', Colors.amber),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Divider(height: 1, color: Colors.black12),
        ),
        _buildNotificationRow(context, 'Prediksi panen', '27 hari lagi', Colors.amber),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Divider(height: 1, color: Colors.black12),
        ),
        _buildNotificationRow(context, '⚠️ Waspada Wereng', 'Radius 3 km', Colors.red),
      ],
    );
  }

  Widget _buildOriginalRecommendationCardInner(
    String title,
    String description,
    IconData icon,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  Widget _buildListTileCard(
    String title,
    String valueLeft,
    String labelRight,
    String valueRight,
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
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F8F1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF0A5C34), size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  valueLeft,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  if (labelRight == 'Karawang')
                    const Icon(Icons.location_on_outlined, size: 12, color: Colors.grey),
                  Text(
                    labelRight,
                    style: const TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                ],
              ),
              Text(
                valueRight,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          
        ],
      ),
    );
  }

  Widget _buildNotificationsList(BuildContext context) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildNotificationRow(context, 'Pupuk susulan', '3 hari lagi', Colors.amber),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(height: 1, color: Colors.black12),
          ),
          _buildNotificationRow(context, 'Prediksi panen', '27 hari lagi', Colors.amber),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(height: 1, color: Colors.black12),
          ),
          _buildNotificationRow(context, '⚠️ Waspada Wereng', 'Radius 3 km', Colors.red),
        ],
      ),
    );
  }

  Widget _buildNotificationRow(BuildContext context, String title, String trailing, Color dotColor) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const NotifikasiScreen()),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Text(
                  trailing,
                  style: const TextStyle(
                    fontSize: 12,
                    color: const Color(0xFF0A5C34),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOriginalRecommendationCard(
    String title,
    String description,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(fontSize: 11, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class HeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height - 40);
    path.quadraticBezierTo(
      size.width / 4,
      size.height,
      size.width / 2,
      size.height - 20,
    );
    path.quadraticBezierTo(
      size.width * 3 / 4,
      size.height - 40,
      size.width,
      size.height - 10,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class LineChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paintLine = Paint()
      ..color = const Color(0xFF0A5C34)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final paintFill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF0A5C34).withOpacity(0.3),
          Colors.white.withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final paintDotOuter = Paint()..color = Colors.white;
    final paintDotInner = Paint()..color = Colors.amber;
    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    final points = [
      Offset(0, size.height * 0.8),
      Offset(size.width * 0.2, size.height * 0.4),
      Offset(size.width * 0.6, size.height * 0.3),
      Offset(size.width * 0.9, size.height * 0.2),
    ];

    final path = Path();
    path.moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    final fillPath = Path.from(path);
    fillPath.lineTo(size.width, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();
    canvas.drawPath(fillPath, paintFill);
    canvas.drawPath(path, paintLine);

    final labelsY = ['0', '10', '20', '30', '40'];
    for (int i = 0; i < labelsY.length; i++) {
      final y = size.height - (i * (size.height / 4));
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()
          ..color = Colors.grey.shade200
          ..strokeWidth = 1,
      );

      textPainter.text = TextSpan(
        text: labelsY[i],
        style: const TextStyle(color: Colors.black54, fontSize: 10),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(0, y - 14));
    }

    final labelsX = ['2024', '2025', '2026'];
    for (int i = 0; i < labelsX.length; i++) {
      textPainter.text = TextSpan(
        text: labelsX[i],
        style: const TextStyle(color: Colors.black54, fontSize: 11),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(points[i + 1].dx - 12, size.height + 8));
    }

    final values = ['24', '26', '27'];
    for (int i = 1; i < points.length; i++) {
      canvas.drawCircle(points[i], 6, paintDotOuter);
      canvas.drawCircle(points[i], 4, paintDotInner);

      textPainter.text = TextSpan(
        text: values[i - 1],
        style: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(points[i].dx - 6, points[i].dy - 20));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// =====================================================================
// KELAS-KELAS ORIGINAL ANDA (Dikembalikan seperti semula agar tidak error)
// =====================================================================

class DataLahanModule extends StatefulWidget {
  const DataLahanModule({super.key});

  @override
  State<DataLahanModule> createState() => _DataLahanModuleState();
}

class _DataLahanModuleState extends State<DataLahanModule> {
  // ── State variables ──────────────────────────────────────────────────
  String _selectedUnit = 'Hektar';
  String? _selectedKecamatan;
  String? _selectedVarietas;
  final TextEditingController _luasController = TextEditingController();
  final TextEditingController _namaLahanController = TextEditingController();

  double _totalLahanAktif = 0.0;
  bool _isLoading = true;
  bool _isSubmitting = false;
  List<dynamic> _plantings = [];

  @override
  void initState() {
    super.initState();
    _fetchLahan();
  }

  Future<void> _fetchLahan() async {
    final res = await ApiService.getPlantings();
    if (res['success'] && mounted) {
      final List<dynamic> data = res['data'];
      double total = 0;
      for (var p in data) {
        if (p['status'] != 'harvested') {
          total += double.tryParse(p['area_hectares'].toString()) ?? 0.0;
        }
      }
      setState(() {
        _plantings = data;
        _totalLahanAktif = total;
        _isLoading = false;
      });
    } else if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _submitForm() async {
    if (_namaLahanController.text.isEmpty || _luasController.text.isEmpty || _selectedKecamatan == null || _selectedVarietas == null || _selectedVarietas!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap lengkapi semua data')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    // Convert to Hectares
    final text = _luasController.text.replaceAll(',', '.');
    final inputValue = double.tryParse(text) ?? 0;
    double inHektar = inputValue;
    if (_selectedUnit == 'Bata') {
      inHektar = inputValue / 700;
    } else if (_selectedUnit == 'Meter²') {
      inHektar = inputValue / 10000;
    }

    final payload = {
      'location_name': _namaLahanController.text,
      'latitude': -6.3024,
      'longitude': 107.3053,
      'area_hectares': inHektar,
      'planting_date': DateTime.now().toIso8601String().split('T')[0],
      'rice_variety': _selectedVarietas ?? '',
      'notes': 'Kec. $_selectedKecamatan',
      'district': _selectedKecamatan,
      'village': '',
    };

    final result = await ApiService.submitPlanting(payload);
    
    if (mounted) {
      setState(() => _isSubmitting = false);
      if (result['success']) {
        showDialog(
          context: context,
          builder: (context) => Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            backgroundColor: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: const BoxDecoration(
                      color: Color(0xFF4CAF50),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check_rounded, color: Colors.white, size: 48),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Berhasil!',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    result['message'] ?? 'Lahan berhasil ditambahkan.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F5B33),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Tutup',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        _namaLahanController.clear();
        _luasController.clear();
        setState(() {
          _selectedKecamatan = null;
          _selectedVarietas = null;
          _selectedUnit = 'Hektar';
        });
        _fetchLahan(); // Refresh the list and total
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Gagal menambahkan lahan')),
        );
      }
    }
  }

  static const List<String> _varietasOptions = [
    'Ciherang', 'IR64', 'Mekongga', 'Inpari 32', 'Inpari 42',
    'Situ Bagendit', 'Ciliwung', 'Rojolele', 'Pandan Wangi', 'Lainnya',
  ];

  // ── Konversi satuan ──────────────────────────────────────────────────
  // 1 Hektar = 10.000 m² = 700 Bata (1 Bata ≈ 14,286 m²)
  void _onUnitChanged(String? newUnit) {
    if (newUnit == null || newUnit == _selectedUnit) return;
    final text = _luasController.text.replaceAll(',', '.');
    final oldValue = double.tryParse(text);
    if (oldValue != null && oldValue > 0) {
      // Konversi ke Hektar dulu (satuan dasar)
      double inHektar;
      switch (_selectedUnit) {
        case 'Bata':
          inHektar = oldValue / 700;
          break;
        case 'Meter²':
          inHektar = oldValue / 10000;
          break;
        default:
          inHektar = oldValue;
      }
      // Konversi dari Hektar ke satuan baru
      double newValue;
      switch (newUnit) {
        case 'Bata':
          newValue = inHektar * 700;
          break;
        case 'Meter²':
          newValue = inHektar * 10000;
          break;
        default:
          newValue = inHektar;
      }
      // Tampilkan angka bersih (hilangkan desimal .0 jika bulat)
      _luasController.text = newValue == newValue.roundToDouble()
          ? newValue.toStringAsFixed(newValue.truncateToDouble() == newValue ? 0 : 2)
          : newValue.toStringAsFixed(2);
    }
    setState(() => _selectedUnit = newUnit);
  }

  @override
  void dispose() {
    _luasController.dispose();
    _namaLahanController.dispose();
    super.dispose();
  }

  // ── Build ────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWhiteAppBar(context),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTopBanner(),
                  const SizedBox(height: 20),
                  // Lahan Aktif Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lahan aktif',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _isLoading ? 'Memuat...' : '${_totalLahanAktif.toStringAsFixed(_totalLahanAktif.truncateToDouble() == _totalLahanAktif ? 0 : 2)} Hektar',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // ── Tambah Lahan Baru Card ──
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tambah Lahan Baru',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // 1) Nama / Identitas Lahan
                        _buildTextFieldWidget(
                          controller: _namaLahanController,
                          label: 'Nama Lahan',
                          hint: 'Contoh: Sawah Blok A',
                        ),
                        const SizedBox(height: 16),

                        // 2) Luas Lahan + Unit (Hektar / Bata / Meter²)
                        const Text(
                          'Luas Lahan',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  border: Border(right: BorderSide(color: Colors.grey.shade300)),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _selectedUnit,
                                    icon: const Icon(Icons.arrow_drop_down, color: Colors.grey),
                                    style: const TextStyle(fontSize: 14, color: Colors.black87, fontWeight: FontWeight.bold),
                                    items: ['Hektar', 'Bata', 'Meter²'].map((String value) {
                                      return DropdownMenuItem<String>(
                                        value: value,
                                        child: Text(value),
                                      );
                                    }).toList(),
                                    onChanged: _onUnitChanged,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: TextField(
                                  controller: _luasController,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  decoration: InputDecoration(
                                    hintText: 'Contoh: 1.5',
                                    hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // 3) Kecamatan — Autocomplete (30 kecamatan Karawang)
                        _buildKecamatanAutocomplete(),
                        const SizedBox(height: 16),

                        // 5) Varietas Padi
                        _buildVarietasDropdown(),
                        const SizedBox(height: 24),

                        // Tombol Submit
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isSubmitting ? null : _submitForm,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0F5B33),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _isSubmitting 
                              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Text(
                                  'Tambahkan Lahan',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Daftar Lahan Pertanian',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_isLoading)
                    const Center(child: CircularProgressIndicator(color: Color(0xFF0A5C34)))
                  else if (_plantings.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200, width: 1.5),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Belum ada lahan terdaftar.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.black45,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Silakan gunakan form di atas untuk\nmenambahkan lahan baru.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.black45,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Column(
                      children: _plantings.map((lahan) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(20),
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    lahan['location_name'] ?? 'Lahan',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: lahan['status'] == 'growing' ? Colors.green.shade50 : Colors.blue.shade50,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      lahan['status'] == 'growing' ? 'Aktif' : (lahan['status'] ?? '-'),
                                      style: TextStyle(
                                        color: lahan['status'] == 'growing' ? Colors.green.shade700 : Colors.blue.shade700,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  const Icon(Icons.square_foot, size: 16, color: Colors.black54),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${lahan['area_hectares']} Hektar',
                                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.eco_outlined, size: 16, color: Colors.black54),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Varietas: ${lahan['rice_variety'] ?? '-'}',
                                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.location_on_outlined, size: 16, color: Colors.black54),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      lahan['notes'] ?? '-',
                                      style: const TextStyle(fontSize: 14, color: Colors.black87),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Helper Widgets ───────────────────────────────────────────────────

  Widget _buildTopBanner() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: const DecorationImage(
          image: AssetImage('assets/images/bg_db.png'),
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0A5C34).withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              const Color(0xFF0A5C34).withOpacity(0.9),
              const Color(0xFF0A5C34).withOpacity(0.65),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Data Lahan',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pantau dan kelola lahan pertanian Anda secara terintegrasi.',
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWhiteAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 0, 64, 33).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Image.asset('assets/images/logo_padi.png', height: 28),
              ),
              const SizedBox(width: 12),
              const Text(
                'PADIKU',
                style: TextStyle(
                  color: AppColors.riceGreen,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.history, color: Colors.grey.shade700),
                onPressed: () {},
              ),
              IconButton(
                icon: Icon(
                  Icons.notifications_none,
                  color: Colors.grey.shade700,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const NotifikasiScreen()),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// TextField generik tanpa icon prefix dengan label di atas
  Widget _buildTextFieldWidget({
    required TextEditingController controller,
    required String label,
    required String hint,
    bool isNumber = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF0A5C34), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  /// Autocomplete Kecamatan — 30 kecamatan Karawang
  Widget _buildKecamatanAutocomplete() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Kecamatan',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        Autocomplete<String>(
          optionsBuilder: (TextEditingValue textEditingValue) {
            if (textEditingValue.text.isEmpty) return kecamatanKarawang;
            return kecamatanKarawang.where((String kec) {
              return kec.toLowerCase().contains(textEditingValue.text.toLowerCase());
            });
          },
          onSelected: (String selected) {
            setState(() {
              _selectedKecamatan = selected;
            });
          },
          fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
            return TextField(
              controller: textEditingController,
              focusNode: focusNode,
              decoration: InputDecoration(
                hintText: 'Pilih / Cari Kecamatan',
                hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                suffixIcon: const Icon(Icons.arrow_drop_down, color: Colors.grey, size: 24),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF0A5C34), width: 1.5),
                ),
              ),
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 200, maxWidth: 300),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shrinkWrap: true,
                    itemCount: options.length,
                    itemBuilder: (BuildContext context, int index) {
                      final String option = options.elementAt(index);
                      return InkWell(
                        onTap: () => onSelected(option),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                          child: Text(option, style: const TextStyle(fontSize: 14, color: Colors.black87)),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildVarietasDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Varietas Padi',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        Autocomplete<String>(
          initialValue: TextEditingValue(text: _selectedVarietas ?? ''),
          optionsBuilder: (TextEditingValue textEditingValue) {
            if (textEditingValue.text.isEmpty) return _varietasOptions;
            return _varietasOptions.where((String varietas) {
              return varietas.toLowerCase().contains(textEditingValue.text.toLowerCase());
            });
          },
          onSelected: (String selected) {
            setState(() {
              _selectedVarietas = selected;
            });
          },
          fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
            return TextField(
              controller: textEditingController,
              focusNode: focusNode,
              onChanged: (val) {
                _selectedVarietas = val;
              },
              decoration: InputDecoration(
                hintText: 'Pilih / Cari Varietas Padi',
                hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                suffixIcon: const Icon(Icons.arrow_drop_down, color: Colors.grey, size: 24),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF0A5C34), width: 1.5),
                ),
              ),
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 200, maxWidth: 300),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shrinkWrap: true,
                    itemCount: options.length,
                    itemBuilder: (BuildContext context, int index) {
                      final String option = options.elementAt(index);
                      return InkWell(
                        onTap: () => onSelected(option),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                          child: Text(option, style: const TextStyle(fontSize: 14, color: Colors.black87)),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class JadwalTanamModule extends StatelessWidget {
  const JadwalTanamModule({super.key});

  @override
  Widget build(BuildContext context) {
    return _buildModernModuleLayout(
      title: 'Jadwal Tanam',
      subtitle:
          'Ikuti fase pertumbuhan tanaman dengan tampilan yang lebih informatif dan nyaman dilihat.',
      icon: Icons.calendar_month_rounded,
      badge: 'Musim Tanam',
      children: [
        const SizedBox(height: 20),
        Row(
          children: [
            _buildQuickInfoChip(
              label: 'Status musim',
              value: 'Optimal',
              icon: Icons.wb_sunny_rounded,
            ),
            const SizedBox(width: 12),
            _buildQuickInfoChip(
              label: 'Target panen',
              value: '12 Juli 2026',
              icon: Icons.flag_rounded,
              iconColor: AppColors.riceYellow,
            ),
          ],
        ),
        const SizedBox(height: 24),
        _buildSectionHeading(
          'Akses cepat',
          'Fitur pencatatan dan kalender tetap sama, tampilannya dibuat lebih selaras dengan beranda.',
        ),
        const SizedBox(height: 14),
        _buildJadwalCard(
          context,
          'Input Tanggal Tanam',
          'Catat tanggal mulai tanam',
          Icons.event_available_rounded,
          AppColors.riceGreen,
        ),
        const SizedBox(height: 12),
        _buildJadwalCard(
          context,
          'Kalender Tanam',
          'Lihat jadwal tanaman',
          Icons.calendar_month_rounded,
          AppColors.riceYellow,
        ),
        const SizedBox(height: 24),
        _buildSectionHeading(
          'Fase pertumbuhan',
          'Progress dibuat lebih jelas dengan indikator visual yang lebih modern.',
        ),
        const SizedBox(height: 14),
        _buildGrowthPhase(
          'Tanam',
          'Fase awal penanaman',
          Icons.grain,
          AppColors.riceGreen,
          true,
        ),
        const SizedBox(height: 10),
        _buildGrowthPhase(
          'Vegetatif',
          'Pertumbuhan daun dan batang',
          Icons.eco_outlined,
          AppColors.riceYellow,
          true,
        ),
        const SizedBox(height: 10),
        _buildGrowthPhase(
          'Pembungaan',
          'Fase pembentukan bunga',
          Icons.local_florist,
          AppColors.riceOrange,
          false,
        ),
        const SizedBox(height: 10),
        _buildGrowthPhase(
          'Panen',
          'Siap untuk dipanen',
          Icons.agriculture,
          AppColors.riceGold,
          false,
        ),
      ],
    );
  }

  Widget _buildJadwalCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return _buildModernActionCard(
      title: title,
      subtitle: subtitle,
      icon: icon,
      color: color,
      onTap: () {},
    );
  }

  Widget _buildGrowthPhase(
    String title,
    String description,
    IconData icon,
    Color color,
    bool isCompleted,
  ) {
    return _buildModernStatusTile(
      title: title,
      description: description,
      icon: icon,
      color: color,
      isActive: isCompleted,
    );
  }
}

class LaporHamaModule extends StatefulWidget {
  const LaporHamaModule({super.key});

  @override
  State<LaporHamaModule> createState() => _LaporHamaModuleState();
}

class _LaporHamaModuleState extends State<LaporHamaModule> {
  String? _selectedLahan;
  String? _selectedHama;
  String? _selectedSeverity;
  final TextEditingController _descriptionController = TextEditingController();
  
  bool _isLoading = false;
  File? _imageFile;
  
  List<String> _lahanOptions = ['Sedang memuat lahan...'];
  bool _isLoadingLahan = true;

  final List<String> _hamaOptions = ['Wereng', 'Tikus', 'Walang Sangit', 'Belalang', 'Ulat Grayak', 'Penyakit Blas', 'Lainnya'];
  final List<String> _severityOptions = ['Ringan', 'Sedang', 'Parah'];

  @override
  void initState() {
    super.initState();
    _fetchLahanOptions();
  }

  Future<void> _fetchLahanOptions() async {
    final res = await ApiService.getPlantings();
    if (res['success'] && mounted) {
      final List<dynamic> data = res['data'];
      final List<String> loadedLahan = [];
      for (var p in data) {
        if (p['location_name'] != null && p['location_name'].toString().trim().isNotEmpty) {
          loadedLahan.add(p['location_name'].toString());
        }
      }
      setState(() {
        if (loadedLahan.isEmpty) {
          _lahanOptions = ['Belum ada lahan'];
        } else {
          _lahanOptions = loadedLahan;
        }
        _isLoadingLahan = false;
        // Optionally auto-select if only one lahan
        if (loadedLahan.length == 1) _selectedLahan = loadedLahan[0];
      });
    } else if (mounted) {
      setState(() {
        _lahanOptions = ['Gagal memuat lahan'];
        _isLoadingLahan = false;
      });
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);

    if (image != null) {
      setState(() {
        _imageFile = File(image.path);
      });
    }
  }

  Future<void> _submitReport() async {
    if (_selectedLahan == null || _selectedHama == null || _selectedSeverity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi data sawah, hama, dan keparahan terlebih dahulu.')),
      );
      return;
    }
    
    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Anda harus mengambil foto hama terlebih dahulu!')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final data = {
      'pest_type': _selectedHama,
      'severity': _selectedSeverity!.toLowerCase(),
      'report_date': DateTime.now().toIso8601String().split('T')[0],
      'description': 'Lahan: . Kondisi: . (GPS Otomatis)',
      'planting_id': 1, 
      'photo': _imageFile!.path,
    };

    final result = await ApiService.submitPestReport(data);

    setState(() {
      _isLoading = false;
    });

    if (result['success']) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Laporan berhasil dikirim!')),
      );
      setState(() {
        _selectedLahan = null;
        _selectedHama = null;
        _selectedSeverity = null;
        _descriptionController.clear();
        _imageFile = null;
      });
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Gagal dikirim!')),
      );
    }
  }

  Widget _buildDropdown(String label, String? value, List<String> items, Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        Autocomplete<String>(
          initialValue: TextEditingValue(text: value ?? ''),
          optionsBuilder: (TextEditingValue textEditingValue) {
            if (textEditingValue.text.isEmpty) return items;
            return items.where((String item) {
              return item.toLowerCase().contains(textEditingValue.text.toLowerCase());
            });
          },
          onSelected: (String selected) {
            onChanged(selected);
          },
          fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
            return TextField(
              controller: textEditingController,
              focusNode: focusNode,
              onChanged: (val) {
                onChanged(val);
              },
              decoration: InputDecoration(
                hintText: 'Pilih',
                hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                suffixIcon: const Icon(Icons.arrow_drop_down, color: Colors.grey),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.riceGreen, width: 1.5)),
              ),
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: 200, maxWidth: MediaQuery.of(context).size.width - 40),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shrinkWrap: true,
                    itemCount: options.length,
                    itemBuilder: (BuildContext context, int index) {
                      final String option = options.elementAt(index);
                      return InkWell(
                        onTap: () => onSelected(option),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                          child: Text(option, style: const TextStyle(fontSize: 14, color: Colors.black87)),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildWhiteAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 0, 64, 33).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Image.asset('assets/images/logo_padi.png', height: 28, errorBuilder: (context, error, stackTrace) => const Icon(Icons.eco, color: Color(0xFF0A5C34))),
              ),
              const SizedBox(width: 12),
              const Text(
                'PADIKU',
                style: TextStyle(
                  color: AppColors.riceGreen,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.history, color: Colors.grey.shade700),
                onPressed: () {},
              ),
              IconButton(
                icon: Icon(
                  Icons.notifications_none,
                  color: Colors.grey.shade700,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const NotifikasiScreen()),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildModernModuleLayout(
      appBar: _buildWhiteAppBar(context),
      title: 'Lapor Hama',
      subtitle: 'Laporkan hama langsung dari lahan dengan form yang lebih cepat dan lokasi GPS otomatis.',
      icon: Icons.bug_report_rounded,
      badge: 'Laporan Cepat',
      children: [
        const SizedBox(height: 24),
        const Text(
          'Foto Hama (Eco-Cam)',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: _imageFile != null
              ? Stack(
                  alignment: Alignment.bottomLeft,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(_imageFile!, width: double.infinity, height: 200, fit: BoxFit.cover),
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
                      ),
                      child: Text(
                        '📍 Lokasi Lahan\n👤 Pelapor: Petani\n🕒 ${DateTime.now().toString().substring(0, 16)}\n🌐 Geotag Otomatis Aktif', 
                        style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.4)
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: Color(0xFFEAF4EC),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt, color: Color(0xFF135A35), size: 32),
                    ),
                    const SizedBox(height: 16),
                    const Text('Belum ada foto', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4),
                    const Text('Ambil foto langsung di lokasi kejadian', style: TextStyle(color: Colors.grey, fontSize: 13)),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _takePhoto,
                      icon: const Icon(Icons.camera_alt, size: 18),
                      label: const Text('Buka Kamera Pintar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF135A35),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                        elevation: 0,
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Icon(Icons.check_circle, color: Colors.green, size: 16),
            SizedBox(width: 6),
            Expanded(
              child: Text(
                'Dilindungi dengan sistem anti-hoax (Watermark GPS & Waktu otomatis).',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _buildDropdown('Pilih Lahan', _selectedLahan, _lahanOptions, (val) => setState(() => _selectedLahan = val)),
        const SizedBox(height: 16),
        _buildDropdown('Pilih Jenis Hama', _selectedHama, _hamaOptions, (val) => setState(() => _selectedHama = val)),
        const SizedBox(height: 16),
        _buildDropdown('Tingkat Keparahan', _selectedSeverity, _severityOptions, (val) => setState(() => _selectedSeverity = val)),
        const SizedBox(height: 16),
        const Text(
          'Deskripsi Kondisi (Opsional)',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _descriptionController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Contoh: Hama mulai menyerang daun',
            hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.riceGreen, width: 1.5)),
          ),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _submitReport,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.riceGreen,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: _isLoading 
                ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Kirim Laporan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ),
        const SizedBox(height: 40),
      ],
    );
  }
}

class RekomendasiBudidayaModule extends StatelessWidget {
  const RekomendasiBudidayaModule({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Container(
              decoration: BoxDecoration(
                gradient: AppColors.riceGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const Icon(
                    Icons.lightbulb,
                    size: 48,
                    color: AppColors.riceWhite,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Artikel Pertanian',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.riceWhite,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Bacaan bermanfaat seputar pertanian',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.riceCream,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          _buildRecommendationCard(
            'Gunakan Mulsa Jerami',
            'Menjaga kelembaban tanah dan menekan pertumbuhan gulma',
            Icons.eco_outlined,
            AppColors.riceGreen,
          ),
          const SizedBox(height: 12),
          _buildRecommendationCard(
            'Hindari Pembakaran Jerami',
            'Jerami dapat dijadikan kompos untuk kesuburan tanah',
            Icons.remove_circle_outline,
            Colors.red,
          ),
          const SizedBox(height: 12),
          _buildRecommendationCard(
            'Tambah Bahan Organik',
            'Pupuk kandang atau kompos untuk meningkatkan struktur tanah',
            Icons.compost,
            AppColors.riceYellow,
          ),
          const SizedBox(height: 12),
          _buildRecommendationCard(
            'Waspada Kekeringan',
            'Pastikan sistem irigasi berfungsi baik saat musim kemarau',
            Icons.water_drop_outlined,
            Colors.blue,
          ),
          const SizedBox(height: 12),
          _buildRecommendationCard(
            'Rotasi Tanaman',
            'Tanam tanaman berbeda setiap musim untuk menjaga kesuburan',
            Icons.autorenew,
            AppColors.riceOrange,
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationCard(
    String title,
    String description,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PupukSubsidiModule extends StatefulWidget {
  const PupukSubsidiModule({super.key});

  @override
  State<PupukSubsidiModule> createState() => _PupukSubsidiModuleState();
}

class _PupukSubsidiModuleState extends State<PupukSubsidiModule> {
  String? selectedLahan;
  
  // Dummy data lahan & status jadwal (bisa diganti api nanti)
  final List<Map<String, dynamic>> dummyLahan = [
    {'id': '1', 'nama': 'Sawah Dawuan Timur (1.2 Ha)', 'terjadwal': true},
    {'id': '2', 'nama': 'Sawah Cikampek (0.8 Ha)', 'terjadwal': false},
  ];

  @override
  Widget build(BuildContext context) {
    bool isTerjadwal = false;
    if (selectedLahan != null) {
      final lahan = dummyLahan.firstWhere((element) => element['id'] == selectedLahan);
      isTerjadwal = lahan['terjadwal'];
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Soft background
      appBar: AppBar(
        title: const Text('Ambil Pupuk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Dropdown Pilih Lahan
            const Text('Pilih Lahan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200, width: 1.5),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  hint: const Text('Pilih lahan Anda'),
                  value: selectedLahan,
                  items: dummyLahan.map((lahan) {
                    return DropdownMenuItem<String>(
                      value: lahan['id'],
                      child: Text(lahan['nama']),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedLahan = value;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            if (selectedLahan == null)
              const Center(
                child: Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: Text('Silakan pilih lahan terlebih dahulu', style: TextStyle(color: Colors.grey)),
                ),
              )
            else if (!isTerjadwal)
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: Column(
                    children: const [
                      Icon(Icons.info_outline, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('Bukan Penerima Pupuk / Belum Terjadwal', 
                        style: TextStyle(color: Colors.black54, fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: 8),
                      Text('Barcode akan muncul 1 hari setelah admin menjadwalkan pengambilan.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Sisa Kuota Pupuk
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A5C34),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: const Color(0xFF0A5C34).withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 8)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Sisa Kuota Musim Tanam Ini', style: TextStyle(color: Colors.white70, fontSize: 14)),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildQuotaItem('Urea', '200', 'kg'),
                            Container(height: 40, width: 1, color: Colors.white24),
                            _buildQuotaItem('NPK', '150', 'kg'),
                            Container(height: 40, width: 1, color: Colors.white24),
                            _buildQuotaItem('Organik', '50', 'kg'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // 2. Tiket Jadwal Pengambilan (Dari Input Admin)
                  const Text('Jadwal Pengambilan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200, width: 1.5),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
                          child: const Icon(Icons.local_shipping_outlined, color: Colors.orange, size: 32),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('Tahap 1 • Tersedia', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
                              SizedBox(height: 4),
                              Text('20 - 25 Agustus 2026', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87)),
                              SizedBox(height: 4),
                              Text('Kios Tani Makmur (Bpk. Yanto)', style: TextStyle(color: Colors.black54, fontSize: 14)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // 3. QR Code (Untuk di scan oleh Kelompok Tani / Kios)
                  const Text('Identitas Penebusan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200, width: 1.5),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Tunjukkan QR Code ini kepada Kios atau Ketua Poktan saat mengambil pupuk.', 
                          textAlign: TextAlign.center, 
                          style: TextStyle(color: Colors.black54, fontSize: 14, height: 1.4),
                        ),
                        const SizedBox(height: 24),
                        // Mockup QR Code
                        Container(
                          width: 220,
                          height: 220,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.black87, width: 4),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.qr_code_2, size: 140, color: Colors.black87),
                                SizedBox(height: 4),
                                Text('ID: P-092026-X', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuotaItem(String name, String value, String unit) {
    return Column(
      children: [
        Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 15)),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 28)),
            const SizedBox(width: 4),
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(unit, style: const TextStyle(color: Colors.white70, fontSize: 13)),
            ),
          ],
        ),
      ],
    );
  }
}

class NeracaPanganModule extends StatelessWidget {
  const NeracaPanganModule({super.key});

  @override
  Widget build(BuildContext context) {
    return _buildModuleContent(context, 'Neraca Pangan', Icons.restaurant_outlined, [
      {'title': 'Produksi Beras', 'route': Routes.produksiBeras},
      {'title': 'Kebutuhan Beras', 'route': Routes.kebutuhanBeras},
      {'title': 'Surplus & Defisit', 'route': Routes.surplusDefisit},
      {
        'title': 'Prediksi Ketersediaan Pangan',
        'route': Routes.prediksiKetersediaan,
      },
    ]);
  }
}

class PetaPertanianModule extends StatelessWidget {
  const PetaPertanianModule({super.key});

  @override
  Widget build(BuildContext context) {
    return _buildModuleContent(context, 'Peta Pertanian Karawang', Icons.map_outlined, [
      {'title': 'Sebaran Sawah', 'route': Routes.sebaranSawah},
      {'title': 'Sebaran Produksi', 'route': Routes.sebaranProduksi},
      {'title': 'Sebaran Panen', 'route': Routes.sebaranPanen},
      {
        'title': 'Wilayah Rawan Alih Fungsi',
        'route': Routes.wilayahRawanAlihFungsi,
      },
    ]);
  }
}

class LaporanModule extends StatelessWidget {
  const LaporanModule({super.key});

  @override
  Widget build(BuildContext context) {
    return _buildModuleContent(context, 'Laporan', Icons.assessment_outlined, [
      {'title': 'Laporan Produksi', 'route': Routes.laporanProduksi},
      {'title': 'Laporan Panen', 'route': Routes.laporanPanen},
      {'title': 'Laporan Pupuk', 'route': Routes.laporanPupuk},
      {
        'title': 'Laporan Ketahanan Pangan',
        'route': Routes.laporanKetahananPangan,
      },
    ]);
  }
}

class PengaturanModule extends StatelessWidget {
  const PengaturanModule({super.key});

  @override
  Widget build(BuildContext context) {
    return _buildModuleContent(context, 'Pengaturan', Icons.settings_outlined, [
      {'title': 'Profil', 'route': Routes.profil},
      {'title': 'Kelola Pengguna', 'route': Routes.kelolaPengguna},
      {'title': 'Hak Akses', 'route': Routes.hakAkses},
    ]);
  }
}

class MenuModule extends StatefulWidget {
  const MenuModule({super.key});

  @override
  State<MenuModule> createState() => _MenuModuleState();
}

class _MenuModuleState extends State<MenuModule> {
  String _userName = '-';
  String _userNik = '-';
  String _userPhone = '-';
  String _userVillage = '-';
  String _userFarmerType = '-';
  String _userPhoto = '';
  bool _isUploadingPhoto = false;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _userName = prefs.getString('user_name') ?? '-';
        _userNik = prefs.getString('user_nik') ?? '-';
        _userPhone = prefs.getString('user_phone') ?? '-';
        _userVillage = prefs.getString('user_village') ?? '-';
        String farmerType = prefs.getString('user_farmer_type') ?? '-';
        if (farmerType.toLowerCase() == 'pemilik') {
          _userFarmerType = 'Pemilik Lahan';
        } else if (farmerType.toLowerCase() == 'penggarap') {
          _userFarmerType = 'Petani Penggarap';
        } else {
          _userFarmerType = farmerType;
        }
        _userPhoto = prefs.getString('user_photo') ?? '';
      });
    }
  }

  Future<void> _pickAndUploadPhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _isUploadingPhoto = true;
      });

      final result = await ApiService.updateProfilePhoto(image);

      if (mounted) {
        setState(() {
          _isUploadingPhoto = false;
        });
        
        if (result['success']) {
          setState(() {
            _userPhoto = result['photo_path'];
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Foto profil berhasil diperbarui', style: TextStyle(color: Colors.white)), backgroundColor: Colors.green),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result['message'] ?? 'Gagal memperbarui foto', style: const TextStyle(color: Colors.white)), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  void _showChangePasswordDialog() {
    final _newPasswordController = TextEditingController();
    final _confirmPasswordController = TextEditingController();
    bool _isUpdatingPassword = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Ubah Kata Sandi', style: TextStyle(color: AppColors.riceGreen, fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _newPasswordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Kata Sandi Baru',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.riceGreen)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _confirmPasswordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Konfirmasi Kata Sandi',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.riceGreen)),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: _isUpdatingPassword ? null : () => Navigator.pop(context),
                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.riceGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _isUpdatingPassword
                      ? null
                      : () async {
                          if (_newPasswordController.text.isEmpty || _confirmPasswordController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Harap isi semua kolom')));
                            return;
                          }
                          if (_newPasswordController.text.length < 8) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kata sandi minimal 8 karakter')));
                            return;
                          }
                          if (_newPasswordController.text != _confirmPasswordController.text) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kata sandi tidak cocok')));
                            return;
                          }

                          setStateDialog(() {
                            _isUpdatingPassword = true;
                          });

                          final result = await ApiService.updatePassword(_newPasswordController.text);

                          if (context.mounted) {
                            setStateDialog(() {
                              _isUpdatingPassword = false;
                            });
                            Navigator.pop(context);
                            if (result['success']) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Kata sandi berhasil diubah!'), backgroundColor: Colors.green),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(result['message'] ?? 'Gagal mengubah kata sandi'), backgroundColor: Colors.red),
                              );
                            }
                          }
                        },
                  child: _isUpdatingPassword
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildWhiteAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 0, 64, 33).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Image.asset('assets/images/logo_padi.png', height: 28),
              ),
              const SizedBox(width: 12),
              const Text(
                'PADIKU',
                style: TextStyle(
                  color: AppColors.riceGreen,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.support_agent_outlined, color: Colors.grey.shade700),
                onPressed: () {},
              ),
              IconButton(
                icon: Icon(
                  Icons.notifications_none,
                  color: Colors.grey.shade700,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const NotifikasiScreen()),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 30),
        child: Column(
          children: [
            _buildWhiteAppBar(context),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  // Card 1: Profil Pengguna
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: _pickAndUploadPhoto,
                          child: Stack(
                            children: [
                              CircleAvatar(
                                radius: 50,
                                backgroundColor: AppColors.riceGreen.withOpacity(0.1),
                                backgroundImage: _userPhoto.isNotEmpty
                                    ? NetworkImage('${ApiService.baseUrl}/images/$_userPhoto')
                                    : null,
                                child: _isUploadingPhoto 
                                    ? const CircularProgressIndicator(color: AppColors.riceGreen)
                                    : (_userPhoto.isEmpty
                                      ? const Icon(Icons.person_outline, size: 50, color: AppColors.riceGreen)
                                      : null),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: AppColors.riceGreen,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.edit_outlined, color: Colors.white, size: 16),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Profil Pengguna',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.riceGreen,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$_userFarmerType • $_userVillage',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Card 2: Informasi Personal
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F8F1),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.green.shade50, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.person_outline, color: AppColors.riceGreen, size: 20),
                            const SizedBox(width: 8),
                            const Text(
                              'Informasi Personal',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.riceGreen,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        _buildInfoField('Nama Lengkap', _userName),
                        const Divider(color: Colors.black12, height: 30),
                        _buildInfoField('Nomor Telepon', _userPhone),
                        const Divider(color: Colors.black12, height: 30),
                        _buildInfoField('NIK', _userNik),
                        const Divider(color: Colors.black12, height: 30),
                        _buildInfoField('Lokasi Lahan', _userVillage),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Card 3: Kata Sandi
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F8F1),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.green.shade50, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Icon(Icons.lock_outline, color: AppColors.riceGreen, size: 20),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Kata Sandi',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.riceGreen,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: _showChangePasswordDialog,
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.riceGreen,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text('Ubah', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildInfoField('Kata Sandi Saat Ini', '********'),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Logout Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () async {
                        await ApiService.logout();
                        if (mounted) {
                          Navigator.pushReplacementNamed(context, Routes.login);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade50,
                        foregroundColor: Colors.red,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('Keluar Akun', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.riceGreen,
          ),
        ),
      ],
    );
  }
}

Widget _buildModuleContent(
  BuildContext context,
  String title,
  IconData icon,
  List<Map<String, String>> items,
) {
  return Scaffold(
    appBar: AppBar(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      backgroundColor: Colors.white,
      foregroundColor: Colors.black87,
      elevation: 0,
    ),
    backgroundColor: const Color(0xFFF8F9FA),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: AppColors.riceGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(icon, size: 48, color: AppColors.riceWhite),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.riceWhite,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        ...items.map(
          (item) => Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              leading: Icon(icon, color: AppColors.riceGreen),
              title: Text(item['title']!),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.pushNamed(context, item['route']!);
              },
            ),
          ),
        ),
      ],
    ),
  ));
}
