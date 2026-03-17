import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';
import '../utils/shared_prefs.dart';

class ApiService {
  static Future<http.Response> post(String endpoint, Map body) async {
    final token = await Prefs.getToken();
    return http.post(
      Uri.parse('$baseUrl/$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token'
      },
      body: jsonEncode(body),
    );
  }

  static Future<http.Response> get(String endpoint) async {
    final token = await Prefs.getToken();
    return http.get(
      Uri.parse('$baseUrl/$endpoint'),
      headers: {
        if (token != null) 'Authorization': 'Bearer $token'
      },
    );
  }

  static Future<http.Response> put(String endpoint, Map body) async {
    final token = await Prefs.getToken();
    return http.put(
      Uri.parse('$baseUrl/$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token'
      },
      body: jsonEncode(body),
    );
  }
}
