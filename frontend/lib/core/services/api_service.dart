import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class ApiService {
  static const String _tokenKey = 'jwt_token';

  // ─── Token Management ───────────────────────────────────────
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove('user_id');
    await prefs.remove('user_name');
    await prefs.remove('user_email');
  }

  static Future<Map<String, String>> _authHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ─── HTTP Methods ───────────────────────────────────────────
  static Future<dynamic> get(String path) async {
    final headers = await _authHeaders();
    final response = await http
        .get(
          Uri.parse('${AppConstants.baseUrl}$path'),
          headers: headers,
        )
        .timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  /// Always returns a [List<dynamic>]. Smart-unwraps paginated responses.
  ///
  /// Spring Boot may return:
  ///   • Plain JSON array:  `[{...}, {...}]`
  ///   • Page object:       `{ "content": [...], "totalPages": n, ... }`
  ///   • Custom wrapper:    `{ "data": [...] }` / `{ "results": [...] }`
  static Future<List<dynamic>> getList(String path) async {
    final raw = await get(path);
    if (raw == null) return [];
    if (raw is List) return raw;
    if (raw is Map<String, dynamic>) {
      for (final key in ['content', 'data', 'results', 'items']) {
        if (raw.containsKey(key) && raw[key] is List) {
          return raw[key] as List<dynamic>;
        }
      }
    }
    return [];
  }

  static Future<dynamic> post(String path, Map<String, dynamic> body) async {
    final headers = await _authHeaders();
    final response = await http
        .post(
          Uri.parse('${AppConstants.baseUrl}$path'),
          headers: headers,
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  static Future<dynamic> put(String path, Map<String, dynamic> body) async {
    final headers = await _authHeaders();
    final response = await http
        .put(
          Uri.parse('${AppConstants.baseUrl}$path'),
          headers: headers,
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  static Future<dynamic> patch(String path, Map<String, dynamic> body) async {
    final headers = await _authHeaders();
    final response = await http
        .patch(
          Uri.parse('${AppConstants.baseUrl}$path'),
          headers: headers,
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  static Future<dynamic> delete(String path) async {
    final headers = await _authHeaders();
    final response = await http
        .delete(
          Uri.parse('${AppConstants.baseUrl}$path'),
          headers: headers,
        )
        .timeout(const Duration(seconds: 10));
    return _handleResponse(response);
  }

  static dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return {};
      return jsonDecode(response.body);
    } else {
      String message = 'Something went wrong (${response.statusCode})';
      try {
        final error = jsonDecode(response.body);
        message = (error is Map && error['message'] != null)
            ? error['message'] as String
            : message;
      } catch (_) {}
      throw ApiException(statusCode: response.statusCode, message: message);
    }
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;
  const ApiException({required this.statusCode, required this.message});

  @override
  String toString() => message;
}
