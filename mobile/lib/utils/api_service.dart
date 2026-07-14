import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

class ApiService {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000/api';
    }
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://127.0.0.1:8000/api';
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }

  static Future<Map<String, dynamic>> login(String phone, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode({'phone': phone, 'password': password}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', data['data']['token']);
        await prefs.setInt('user_id', data['data']['user']['id']);
        await prefs.setString('user_name', data['data']['user']['name']);
        await prefs.setString('user_type', data['data']['user']['user_type'] ?? 'petani');
        await prefs.setString('user_nik', data['data']['user']['nik'] ?? '-');
        await prefs.setString('user_phone', data['data']['user']['phone'] ?? '-');
        await prefs.setString('user_village', data['data']['user']['village'] ?? '-');
        await prefs.setString('user_farmer_type', data['data']['user']['farmer_type'] ?? '-');
        await prefs.setString('user_photo', data['data']['user']['profile_photo_path'] ?? '');
        return {'success': true, 'message': data['message']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Login gagal'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Koneksi bermasalah: $e'};
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_id');
    await prefs.remove('user_name');
    await prefs.remove('user_nik');
    await prefs.remove('user_phone');
    await prefs.remove('user_village');
    await prefs.remove('user_farmer_type');
    await prefs.remove('user_photo');
  }

  static Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/register'));
      request.headers.addAll({'Accept': 'application/json'});

      for (var entry in data.entries) {
        if ((entry.key == 'profile_photo' || entry.key == 'ktp_photo') && entry.value != null) {
          final photoData = entry.value as Map<String, dynamic>;
          request.files.add(http.MultipartFile.fromBytes(
            entry.key,
            photoData['bytes'],
            filename: photoData['filename'],
          ));
        } else if (entry.value != null) {
          request.fields[entry.key] = entry.value.toString();
        }
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      var responseData;
      try {
        responseData = jsonDecode(response.body);
      } catch (_) {
        responseData = {'message': response.body};
      }

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {'success': true, 'message': responseData['message'] ?? 'Pendaftaran berhasil'};
      } else {
        return {'success': false, 'message': responseData['message'] ?? 'Pendaftaran gagal'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Koneksi bermasalah: $e'};
    }
  }

  static Future<Map<String, dynamic>> getFarmerGroups() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/farmer-groups'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'data': data['data']};
      } else {
        return {'success': false, 'message': 'Gagal mengambil data kelompok tani'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Koneksi bermasalah: $e'};
    }
  }

  static Future<Map<String, dynamic>> submitPlanting(Map<String, dynamic> plantingData) async {
    try {
      final token = await getToken();
      final userId = await getUserId();
      
      if (token == null || userId == null) {
        return {'success': false, 'message': 'Anda belum login'};
      }

      // Add user_id to payload
      plantingData['user_id'] = userId;

      final response = await http.post(
        Uri.parse('$baseUrl/plantings'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(plantingData),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {'success': true, 'message': 'Jadwal Tanam berhasil disimpan'};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Gagal menyimpan data'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Koneksi bermasalah: $e'};
    }
  }

  static Future<Map<String, dynamic>> getPlantings() async {
    try {
      final token = await getToken();
      if (token == null) {
        return {'success': false, 'message': 'Anda belum login'};
      }

      final response = await http.get(
        Uri.parse('$baseUrl/plantings'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return {'success': true, 'data': data};
      } else {
        return {'success': false, 'message': 'Gagal mengambil data lahan'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Koneksi bermasalah: $e'};
    }
  }

  static Future<Map<String, dynamic>> submitPestReport(Map<String, dynamic> reportData) async {
    try {
      final token = await getToken();
      final userId = await getUserId();
      
      if (token == null || userId == null) {
        return {'success': false, 'message': 'Anda belum login'};
      }

      // Add user_id to payload
      reportData['user_id'] = userId;

      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/pest-reports'));
      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      // Add fields
      reportData.forEach((key, value) {
        if (value != null && key != 'photo') {
          request.fields[key] = value.toString();
        }
      });

      // Add file if exists
      if (reportData.containsKey('photo') && reportData['photo'] != null) {
        String photoPath = reportData['photo'];
        request.files.add(await http.MultipartFile.fromPath('photo', photoPath));
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {'success': true, 'message': 'Laporan hama berhasil dikirim'};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Gagal mengirim laporan'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Koneksi bermasalah: $e'};
    }
  }

  static Future<Map<String, dynamic>> getUserProfile() async {
    try {
      final token = await getToken();
      
      if (token == null) {
        return {'success': false, 'message': 'Anda belum login'};
      }

      final response = await http.get(
        Uri.parse('$baseUrl/user'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Gagal mengambil profil'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Koneksi bermasalah: $e'};
    }
  }

  static Future<Map<String, dynamic>> updatePassword(String newPassword) async {
    try {
      final token = await getToken();
      
      if (token == null) {
        return {'success': false, 'message': 'Anda belum login'};
      }

      final response = await http.post(
        Uri.parse('$baseUrl/user/update-password'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'password': newPassword}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': data['message'] ?? 'Password berhasil diperbarui'};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Gagal memperbarui password'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Koneksi bermasalah: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateProfilePhoto(XFile photo) async {
    try {
      final token = await getToken();
      if (token == null) return {'success': false, 'message': 'Token tidak tersedia'};

      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/user/update-photo'));
      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      request.files.add(http.MultipartFile.fromBytes(
        'profile_photo',
        await photo.readAsBytes(),
        filename: photo.name,
      ));

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      var responseData;
      try {
        responseData = jsonDecode(response.body);
      } catch (_) {
        responseData = {'message': response.body};
      }

      if (response.statusCode == 200 && responseData['success'] == true) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_photo', responseData['photo_path']);
        return {'success': true, 'message': responseData['message'], 'photo_path': responseData['photo_path']};
      } else {
        return {'success': false, 'message': responseData['message'] ?? 'Gagal memperbarui foto'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Koneksi bermasalah: $e'};
    }
  }
}
