// api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // ==================== AUTH (user app) ====================

  static Future<Map<String, dynamic>> register(
      String username, String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 201) {
      return data;
    } else {
      throw Exception(data.toString());
    }
  }

  static Future<Map<String, dynamic>> login(
      String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data.toString());
    }
  }

  static Future<Map<String, dynamic>> getProfile(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/auth/profile/'),
      headers: {'Authorization': 'Token $token'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load profile');
    }
  }

  static Future<Map<String, dynamic>> updateProfile(
      String token, Map<String, dynamic> fields) async {
    final response = await http.put(
      Uri.parse('$baseUrl/auth/profile/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
      body: jsonEncode(fields),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to update profile');
    }
  }

  // ==================== HOTEL CRUD (myapp, token required) ====================

  static Future<List<dynamic>> getHotels(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/hotelDetails/'),
      headers: {'Authorization': 'Token $token'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load hotels');
    }
  }

  static Future<void> createHotel(
      String token, String name, String address, double price) async {
    final response = await http.post(
      Uri.parse('$baseUrl/hotelDetails/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
      body: jsonEncode({
        'name': name,
        'address': address,
        'price': price,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to create hotel');
    }
  }

  static Future<void> updateHotel(String token, int id, String name,
      String address, double price) async {
    final response = await http.put(
      Uri.parse('$baseUrl/hotelDetails/$id/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
      body: jsonEncode({
        'name': name,
        'address': address,
        'price': price,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update hotel');
    }
  }

  static Future<void> deleteHotel(String token, int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/hotelDetails/$id/'),
      headers: {'Authorization': 'Token $token'},
    );

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception('Failed to delete hotel');
    }
  }
}