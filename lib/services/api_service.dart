// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final String baseUrl = 'http://localhost:3000';
 String? token;

  // Login admin, simpan token
  Future<void> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      token = data['token'];
      print('Login sukses, token: $token');
    } else {
      throw Exception('Login gagal: ${response.body}');
    }
  }

  // Helper untuk menambahkan header Authorization
  Map<String, String> _authHeader() {
    if (token == null) throw Exception('Token belum login!');
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Create petugas
  Future<void> createPetugas(
      String username, String email, String password) async {
    print('Token digunakan: $token'); // debug
    final response = await http.post(
      Uri.parse('$baseUrl/petugas'),
      headers: _authHeader(),
      body: jsonEncode(
          {'username': username, 'email': email, 'password': password}),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      print('Petugas berhasil dibuat');
    } else {
      print('Gagal membuat petugas: ${response.body}');
    }
  }

  // =====================
  // Get List Petugas
  // =====================
  Future<List<dynamic>> getPetugas() async {
    final response = await http.get(
      Uri.parse('$baseUrl/petugas'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Gagal ambil petugas: ${response.body}');
    }
  }

  // =====================
  // Update Petugas
  // =====================
  Future<void> updatePetugas(String id, {String? username, String? email, String? password}) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/petugas/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'username': username, 'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      print('Petugas berhasil diupdate');
    } else {
      print('Gagal update petugas: ${response.body}');
    }
  }

  // =====================
  // Delete Petugas
  // =====================
  Future<void> deletePetugas(String id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/petugas/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      print('Petugas berhasil dihapus');
    } else {
      print('Gagal hapus petugas: ${response.body}');
    }
  }
}
