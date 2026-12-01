import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/perfume_model.dart';

class PerfumeApiService {
  static const String baseUrl = 'https://dummyjson.com/products';

  Future<List<PerfumeModel>> getPerfumes() async {
    final url = Uri.parse('$baseUrl/category/fragrances');

    final response = await http.get(url).timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List products = data['products'] ?? [];

      return products
          .map((item) => PerfumeModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception(
        'Gagal mengambil data parfum. Kode: ${response.statusCode}',
      );
    }
  }

  Future<PerfumeModel> getPerfumeDetail(int id) async {
    final url = Uri.parse('$baseUrl/$id');
    final response = await http.get(url).timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return PerfumeModel.fromJson(data);
    } else {
      throw Exception('Gagal mengambil detail parfum.');
    }
  }
}