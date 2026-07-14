import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/api_service.dart';

class KalenderTanamScreen extends StatefulWidget {
  const KalenderTanamScreen({super.key});

  @override
  State<KalenderTanamScreen> createState() => _KalenderTanamScreenState();
}

class _KalenderTanamScreenState extends State<KalenderTanamScreen> {
  String? _selectedLahan;
  List<String> _lahanOptions = ['Sedang memuat lahan...'];
  bool _isLoadingLahan = true;
  List<dynamic> _plantingsData = [];

  String? _selectedMetode = 'Tandur (manual)';
  final List<String> _metodeOptions = [
    'Tandur (manual)',
    'Jajar Legowo',
    'Tabur benih',
    'Mesin tanam',
  ];

  String? _selectedStatus = 'Tanaman Normal';
  final List<String> _statusOptions = [
    'Tanaman Normal',
    'Tanam Ulang',
    'Gagal Tanam',
    'Panen',
  ];

  DateTime _selectedDate = DateTime(2026, 7, 10);
  final TextEditingController _varietasController = TextEditingController(text: 'Ciherang');
  final TextEditingController _luasController = TextEditingController(text: '1.0');

  final List<String> _days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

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
        _plantingsData = data;
        if (loadedLahan.isEmpty) {
          _lahanOptions = ['Belum ada lahan'];
        } else {
          _lahanOptions = loadedLahan;
        }
        _isLoadingLahan = false;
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
    _varietasController.dispose();
    _luasController.dispose();
    super.dispose();
  }

  void _shiftDate(int days) {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: days));
    });
  }

  Future<void> _onSimpan() async {
    bool isOversupply = true; 

    if (isOversupply) {
      bool? confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: const [
              Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
              SizedBox(width: 8),
              Text('Peringatan Kuota', style: TextStyle(fontSize: 18)),
            ],
          ),
          content: const Text(
            'Kuota tanam desa ini penuh (oversupply = batas maksimal hektar minggu ini tercapai).\n\n'
            'Jika Anda tetap menanam saat ini, harga panen nanti berisiko anjlok. Saran: Tunda 1 minggu.',
            style: TextStyle(fontSize: 14, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Tunda 1 Minggu', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Tetap Tanam', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );

      if (confirm != true) {
        return; 
      }
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Jadwal Tanam berhasil disimpan!')),
    );
  }

  Widget _buildCustomAppBar() {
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
                  color: const Color(0xFF0A5C34).withOpacity(0.1),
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
                icon: Icon(Icons.support_agent_rounded, color: Colors.grey.shade700),
                onPressed: () {},
              ),
              IconButton(
                icon: Icon(Icons.notifications_none, color: Colors.grey.shade700),
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextFieldWithIcon(String label, IconData icon, TextEditingController controller, {bool readOnly = false}) {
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
          readOnly: readOnly,
          decoration: InputDecoration(
            hintText: readOnly ? '' : 'Masukkan $label',
            hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            filled: true,
            fillColor: readOnly ? Colors.grey.shade100 : Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF0A5C34), width: 1.5)),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownWithIcon(String label, IconData icon, String? value, List<String> items, Function(String?) onChanged) {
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
                hintText: 'Pilih / Cari',
                hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                suffixIcon: const Icon(Icons.arrow_drop_down, color: Colors.grey, size: 24),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF0A5C34), width: 1.5)),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 120), // Spacer for bottom nav
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCustomAppBar(),
              
              // Hero Card
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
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
                    children: const [
                      Text(
                        'Jadwal Tanam',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Jadwal Tanam Ikuti Fase pertumbuhan tanaman dengan tampilan yang lebih informatif dan nyaman dilihat.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),




              // Rencana Tanggal Tanam
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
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
                      const Text('Rencana Tanggal Tanam', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          InkWell(
                            onTap: () => _shiftDate(-7),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.riceGreen),
                              ),
                              child: const Icon(Icons.remove, color: AppColors.riceGreen),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.green.shade200),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_month_rounded, color: AppColors.riceGreen),
                                const SizedBox(width: 8),
                                Text(
                                  '${_selectedDate.day} ${_selectedDate.month == 7 ? 'Juli' : 'Agustus'} ${_selectedDate.year}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: () => _shiftDate(7),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.riceGreen),
                              ),
                              child: const Icon(Icons.add, color: AppColors.riceGreen),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Petunjuk: Tekan tombol (-) dan (+) untuk menggeser jadwal per minggu.',
                        style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Form
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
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
                    children: [
                      _buildDropdownWithIcon('Pilih Lahan', Icons.landscape_rounded, _selectedLahan, _lahanOptions, (val) {
                        setState(() {
                          _selectedLahan = val;
                          final matchingLahan = _plantingsData.firstWhere(
                            (p) => p['location_name'].toString() == val,
                            orElse: () => null,
                          );
                          if (matchingLahan != null && matchingLahan['area_hectares'] != null) {
                            _luasController.text = matchingLahan['area_hectares'].toString();
                          }
                        });
                      }),
                      const SizedBox(height: 16),
                      _buildTextFieldWithIcon('Varietas Padi', Icons.grass_rounded, _varietasController),
                      const SizedBox(height: 16),
                      _buildDropdownWithIcon('Metode Tanam', Icons.build_rounded, _selectedMetode, _metodeOptions, (val) => setState(() => _selectedMetode = val)),
                      const SizedBox(height: 16),
                      _buildDropdownWithIcon('Status Tanam', Icons.monitor_heart_rounded, _selectedStatus, _statusOptions, (val) => setState(() => _selectedStatus = val)),
                      const SizedBox(height: 16),
                      _buildTextFieldWithIcon('Luas Lahan (Hektar)', Icons.straighten_rounded, _luasController, readOnly: true),
                      
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _onSimpan,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF135A35),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                          child: const Text('Simpan Jadwal Tanam', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Calendar Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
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
                      const Text('Jadwal & Kalender Tanam', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Icon(Icons.chevron_left, color: Colors.grey),
                          Text('Juli 2026', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Icon(Icons.chevron_right, color: Colors.grey),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: _days.map((d) => Text(d, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))).toList(),
                      ),
                      const SizedBox(height: 16),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                        ),
                        itemCount: 31,
                        itemBuilder: (context, index) {
                          int day = index + 1;
                          bool isSelected = day == 10;
                          return Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFF135A35).withOpacity(0.2) : Colors.transparent,
                              shape: BoxShape.circle,
                              border: isSelected ? Border.all(color: const Color(0xFF135A35), width: 2) : null,
                            ),
                            child: Text(
                              day.toString(),
                              style: TextStyle(
                                color: isSelected ? const Color(0xFF135A35) : Colors.black87,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}