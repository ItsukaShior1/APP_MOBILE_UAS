import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/dosen_model.dart';

class DosenRepository {
  /// Mendapatkan daftar dosen dari API
  Future<List<DosenModel>> getDosenList() async {
    final uri = Uri.parse('https://jsonplaceholder.typicode.com/users');
    final response = await http.get(uri, headers: {'Accept': 'application/json'});

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map<DosenModel>((json) {
        // pass address through so DosenModel can parse it
        final mapped = {
          'nama': json['name'] ?? '',
          'nip': json['username'] ?? '',
          'email': json['email'] ?? '',
          'jurusan': json['company']?['name'] ?? '',
          'address': json['address'] ?? <String, dynamic>{},
        };
        return DosenModel.fromJson(mapped);
      }).toList();
    } else {
      throw Exception('Gagal memuat data dosen: ${response.statusCode}');
    }
  }
}
