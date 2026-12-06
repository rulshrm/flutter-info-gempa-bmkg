import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/gempa_model.dart';

class BmkgService {
  static const String _baseUrl = 'https://data.bmkg.go.id/DataMKG/TEWS';

  // 1. Mengambil 1 data gempa terbaru
  Future<GempaModel> fetchAutoGempa() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/autogempa.json'));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final gempaJson =
            decoded['Infogempa']['gempa'] as Map<String, dynamic>;
        return GempaModel.fromJson(gempaJson);
      } else {
        throw Exception(
          'Gagal memuat autogempa (Status: ${response.statusCode})',
        );
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan koneksi: $e');
    }
  }

  // 2. Mengambil daftar gempa terkini M >= 5.0
  Future<List<GempaModel>> fetchGempaTerkini() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/gempaterkini.json'));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final List<dynamic> listData = decoded['Infogempa']['gempa'];
        return listData
            .map((item) => GempaModel.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception(
          'Gagal memuat gempa terkini (Status: ${response.statusCode})',
        );
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan koneksi: $e');
    }
  }

  // 3. Mengambil daftar gempa yang dirasakan masyarakat
  Future<List<GempaModel>> fetchGempaDirasakan() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/gempadirasakan.json'),
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final List<dynamic> listData = decoded['Infogempa']['gempa'];
        return listData
            .map((item) => GempaModel.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception(
          'Gagal memuat gempa dirasakan (Status: ${response.statusCode})',
        );
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan koneksi: $e');
    }
  }
}