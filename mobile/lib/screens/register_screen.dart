import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/app_colors.dart';
import '../utils/routes.dart';
import '../utils/api_service.dart';
import '../data/karawang_wilayah.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const _logoAsset = 'assets/images/logo_padi.png';

  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  bool _isAgreed = false;
  bool _isLoading = false;

  final _nameController = TextEditingController();
  final _nikController = TextEditingController();
  final _phoneController = TextEditingController();
  String? _selectedVillage;
  String? _selectedFarmerType = 'pemilik';
  XFile? _profilePhoto;
  final _passwordController = TextEditingController();

  String _selectedUserType = 'petani';
  String? _selectedFarmerGroup;
  List<dynamic> _farmerGroups = [];
  final _kiosNameController = TextEditingController();
  XFile? _ktpPhoto;

  Future<void> _pickKtpPhoto() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() { _ktpPhoto = pickedFile; });
    }
  }

  Future<void> _fetchFarmerGroups() async {
    final res = await ApiService.getFarmerGroups();
    if (res['success']) {
      setState(() { _farmerGroups = res['data']; });
    }
  }


  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _profilePhoto = pickedFile;
      });
    }
  }


  late ScrollController _scrollController;
  bool _showTitle = false;
  late List<String> _desaList;

  @override
  void initState() {
    super.initState();
    _desaList = desaPerKecamatan.values.expand((list) => list).toList();
    _fetchFarmerGroups();

    _scrollController = ScrollController();
    _showTitle = false;
    _scrollController.addListener(() {
      if (_scrollController.offset > 100 && !_showTitle) {
        setState(() {
          _showTitle = true;
        });
      } else if (_scrollController.offset <= 100 && _showTitle) {
        setState(() {
          _showTitle = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _nameController.dispose();
    _nikController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration({
    required String hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: Colors.grey.shade200, width: 1.5),
    );

    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
      prefixIcon: Icon(prefixIcon, color: Colors.grey),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.riceGreen, width: 1.5),
      ),
      errorBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.errorColor, width: 1.5),
      ),
      focusedErrorBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.errorColor, width: 1.5),
      ),
    );
  }

  Future<void> _submitRegister() async {
    if (_formKey.currentState!.validate()) {
      if (_ktpPhoto == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mohon unggah foto KTP Anda.'), backgroundColor: AppColors.errorColor),
        );
        return;
      }
      setState(() {
        _isLoading = true;
      });

      try {
        final response = await ApiService.register({
          'name': _nameController.text.trim(),
          'nik': _nikController.text.trim(),
          'phone': _phoneController.text.trim(),
          'village': _selectedVillage,
          'password': _passwordController.text,

          'user_type': _selectedUserType,
          if (_selectedUserType == 'petani') 'farmer_type': _selectedFarmerType,
          if (_selectedUserType == 'kelompok_tani') 'farmer_group': _kiosNameController.text.trim(),
          if (_selectedUserType == 'petani' && _selectedFarmerGroup != null) 'farmer_group': _selectedFarmerGroup,
          if (_profilePhoto != null) 'profile_photo': {
            'bytes': await _profilePhoto!.readAsBytes(),
            'filename': _profilePhoto!.name,
          },
          if (_ktpPhoto != null) 'ktp_photo': {
            'bytes': await _ktpPhoto!.readAsBytes(),
            'filename': _ktpPhoto!.name,
          },

        });

        if (!mounted) return;

        if (response['success']) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (ctx) => AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text(
                'Berhasil Mendaftar',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
              content: const Text(
                'Status: Pending / Konfirmasi oleh admin dalam 24 jam melalui nomor WA.\n\nNanti di situ ada informasi kalau sudah dikonfirmasi lewat WA beserta data akun yang sudah didaftarkan (nomor HP dan password).',
                style: TextStyle(color: Colors.grey, height: 1.5),
              ),
              actions: [
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.riceGreen,
                    textStyle: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    Navigator.pushReplacementNamed(context, Routes.login);
                  },
                  child: const Text('Mengerti'),
                ),
              ],
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response['message'] ?? 'Pendaftaran gagal'),
              backgroundColor: AppColors.errorColor,
            ),
          );
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terjadi kesalahan: $e'),
            backgroundColor: AppColors.errorColor,
          ),
        );
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: AnimatedOpacity(
            opacity: _showTitle ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 200),
            child: const Text(
              'Daftar Baru',
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 8.0,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo
                  Center(
                    child: Image.asset(
                      _logoAsset,
                      height: 64,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Welcome Texts
                  const Text(
                    'Daftar Baru',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Isi data diri Anda untuk membuat akun',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 32),

                  // Profile Photo Picker
                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.grey.shade200,
                          backgroundImage: _profilePhoto != null
                              ? (kIsWeb
                                  ? NetworkImage(_profilePhoto!.path)
                                  : FileImage(File(_profilePhoto!.path))) as ImageProvider
                              : null,
                          child: _profilePhoto == null
                              ? const Icon(Icons.person, size: 50, color: Colors.grey)
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: InkWell(
                            onTap: _pickImage,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: AppColors.riceGreen,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),


                  // Dropdown Daftar Sebagai
                  const Text(
                    'Daftar Sebagai',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _selectedUserType,
                    decoration: _inputDecoration(
                      hintText: 'Pilih tipe akun',
                      prefixIcon: Icons.account_circle_outlined,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'petani', child: Text('Petani')),
                      DropdownMenuItem(value: 'kelompok_tani', child: Text('Kelompok Tani')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedUserType = value!;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  // Input Nama Lengkap
                  const Text(
                    'Nama Lengkap',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(fontSize: 15),
                    decoration: _inputDecoration(
                      hintText: 'Nama sesuai KTP',
                      prefixIcon: Icons.person_outline,
                    ),
                    validator: (value) =>
                        (value == null || value.isEmpty) ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),

                  // Input NIK
                  const Text(
                    'NIK (Nomor Induk Kependudukan)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nikController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(fontSize: 15),
                    decoration: _inputDecoration(
                      hintText: 'Masukkan 16 digit NIK',
                      prefixIcon: Icons.badge_outlined,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Wajib diisi';
                      if (value.length != 16) return 'NIK harus 16 digit';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Input No. HP
                  const Text(
                    'Nomor HP',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(fontSize: 15),
                    decoration: _inputDecoration(
                      hintText: '08xxxxxxxxxx',
                      prefixIcon: Icons.phone_android_outlined,
                    ),
                    validator: (value) =>
                        (value == null || value.isEmpty) ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),

                  // Input Desa (Dropdown)
                  const Text(
                    'Desa / Kelurahan',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Autocomplete<String>(
                    optionsBuilder: (TextEditingValue textEditingValue) {
                      if (textEditingValue.text.isEmpty) {
                        return _desaList;
                      }
                      return _desaList.where((String option) {
                        return option.toLowerCase().contains(
                          textEditingValue.text.toLowerCase(),
                        );
                      });
                    },
                    onSelected: (String selection) {
                      setState(() {
                        _selectedVillage = selection;
                      });
                    },
                    fieldViewBuilder:
                        (
                          context,
                          textEditingController,
                          focusNode,
                          onFieldSubmitted,
                        ) {
                          // Initial value sync
                          if (_selectedVillage != null &&
                              textEditingController.text.isEmpty) {
                            textEditingController.text = _selectedVillage!;
                          }
                          return TextFormField(
                            controller: textEditingController,
                            focusNode: focusNode,
                            style: const TextStyle(fontSize: 15),
                            decoration: _inputDecoration(
                              hintText: 'Cari atau pilih Desa',
                              prefixIcon: Icons.home_work_outlined,
                              suffixIcon: const Icon(
                                Icons.search,
                                color: Colors.grey,
                              ),
                            ),
                            onChanged: (value) {
                              _selectedVillage =
                                  value; // keep sync if user types manually
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty)
                                return 'Wajib diisi';
                              if (!_desaList.contains(value))
                                return 'Desa tidak terdaftar';
                              return null;
                            },
                          );
                        },
                    optionsViewBuilder: (context, onSelected, options) {
                      return Align(
                        alignment: Alignment.topLeft,
                        child: Material(
                          elevation: 4,
                          borderRadius: BorderRadius.circular(16),
                          color: Colors.white,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxHeight: 200,
                              maxWidth: 300,
                            ),
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              shrinkWrap: true,
                              itemCount: options.length,
                              itemBuilder: (BuildContext context, int index) {
                                final String option = options.elementAt(index);
                                return InkWell(
                                  onTap: () {
                                    onSelected(option);
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                      horizontal: 16,
                                    ),
                                    child: Text(
                                      option,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),


                  // Dynamic fields based on role
                  if (_selectedUserType == 'petani') ...[
                    const Text(
                      'Status Petani',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedFarmerType,
                      decoration: _inputDecoration(
                        hintText: 'Pilih status',
                        prefixIcon: Icons.agriculture_outlined,
                      ),
                      items: const [
                        DropdownMenuItem(value: 'pemilik', child: Text('Pemilik Lahan')),
                        DropdownMenuItem(value: 'penggarap', child: Text('Petani Penggarap')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedFarmerType = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    const Text(
                      'Siapa Kelompok Tani Kalian?',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedFarmerGroup,
                      decoration: _inputDecoration(
                        hintText: 'Pilih kelompok tani',
                        prefixIcon: Icons.group_outlined,
                      ),
                      items: _farmerGroups.map<DropdownMenuItem<String>>((group) {
                        return DropdownMenuItem<String>(
                          value: group['name'],
                          child: Text('${group['name']} (${group['village']})', overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedFarmerGroup = value;
                        });
                      },
                      validator: (value) => value == null || value.isEmpty ? 'Wajib pilih kelompok tani' : null,
                    ),
                    const SizedBox(height: 16),
                  ] else ...[
                    const Text(
                      'Nama Kios Distributor',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _kiosNameController,
                      textInputAction: TextInputAction.next,
                      style: const TextStyle(fontSize: 15),
                      decoration: _inputDecoration(
                        hintText: '*Nama harus sesuai Google Maps',
                        prefixIcon: Icons.storefront_outlined,
                      ),
                      validator: (value) => (value == null || value.isEmpty) ? 'Wajib diisi' : null,
                    ),
                    const SizedBox(height: 16),
                  ],

                  // KTP Photo
                  const Text(
                    'Foto KTP (Untuk sinkronisasi NIK)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: _pickKtpPhoto,
                    child: Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200, width: 1.5),
                      ),
                      child: _ktpPhoto == null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.credit_card, size: 40, color: Colors.grey),
                                SizedBox(height: 8),
                                Text('Tap untuk unggah foto KTP', style: TextStyle(color: Colors.grey, fontSize: 14)),
                              ],
                            )
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: kIsWeb
                                  ? Image.network(_ktpPhoto!.path, fit: BoxFit.cover, width: double.infinity)
                                  : Image.file(File(_ktpPhoto!.path), fit: BoxFit.cover, width: double.infinity),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
// Input Kata Sandi
                  const Text(
                    'Password',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    style: const TextStyle(fontSize: 15),
                    decoration: _inputDecoration(
                      hintText: 'Minimal 6 karakter',
                      prefixIcon: Icons.lock_outline,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: Colors.grey,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Wajib diisi';
                      if (value.length < 6) return 'Minimal 6 karakter';
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // Checkbox Persetujuan Ketentuan & Privasi
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 24,
                        width: 24,
                        child: Checkbox(
                          value: _isAgreed,
                          activeColor: AppColors.riceGreen,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          onChanged: (value) {
                            setState(() {
                              _isAgreed = value ?? false;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Saya menyetujui ketentuan penggunaan dan kebijakan privasi PADIKU.',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Submit Button with Shadow
                  Container(
                    height: 54,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: (_isAgreed && !_isLoading)
                          ? [
                              BoxShadow(
                                color: AppColors.riceGreen.withOpacity(0.3),
                                blurRadius: 16,
                                offset: const Offset(0, 8),
                              ),
                            ]
                          : [],
                    ),
                    child: ElevatedButton(
                      onPressed: (_isAgreed && !_isLoading)
                          ? _submitRegister
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.riceGreen,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        disabledBackgroundColor: Colors.grey.shade400,
                        disabledForegroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Daftar Akun',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_forward, size: 20),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Login Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Sudah punya akun? ',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, Routes.login);
                        },
                        child: const Text(
                          'Masuk',
                          style: TextStyle(
                            color: AppColors.riceGreen,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
