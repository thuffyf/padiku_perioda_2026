import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  // Ganti dengan API Key OpenWeatherMap milik Anda.
  // Saat ini menggunakan dummy key sehingga jika gagal (401), aplikasi akan memunculkan data mock/tiruan agar desain tetap rapi.
  static const String apiKey = '24c9f5f07d34cfd1f5a5c5bee176b87c';
  static const String city = 'Karawang';

  static Future<Map<String, dynamic>?> fetchWeather() async {
    try {
      final url = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric&lang=id',
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        print(
          'Gagal mengambil data cuaca (API belum diset up): ${response.statusCode}',
        );
        // Mengembalikan data mock (tiruan) sementara jika API key invalid/belum diatur
        return {
          'name': 'Karawang',
          'main': {
            'temp': 28.0,
            'temp_min': 26.0,
            'temp_max': 32.0,
          },
          'weather': [
            {'description': 'Cerah Berawan', 'icon': '02d'},
          ],
        };
      }
    } catch (e) {
      print('Error mengambil data cuaca: $e');
      return {
        'name': 'Karawang',
        'main': {
          'temp': 28.0,
          'temp_min': 26.0,
          'temp_max': 32.0,
        },
        'weather': [
          {'description': 'Cerah Berawan', 'icon': '02d'},
        ],
      };
    }
  }
}
