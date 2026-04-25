import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class AuthProvider with ChangeNotifier {
  final _storage = const FlutterSecureStorage();
  String? _token;
  Map<String, dynamic>? _user;

  String? get token => _token;
  Map<String, dynamic>? get user => _user;
  bool get isAuthenticated => _token != null;
  bool get isAdmin => _user?['role'] == 'admin';

  Future<void> checkAuth() async {
    _token = await _storage.read(key: 'jwt');
    if (_token != null) {
      _decodeToken();
    }
    notifyListeners();
  }

  void _decodeToken() {
    try {
      final parts = _token!.split('.');
      if (parts.length != 3) throw Exception('Invalid token');
      
      final payload = parts[1];
      final String decoded = utf8.decode(base64Url.decode(base64Url.normalize(payload)));
      _user = json.decode(decoded);
    } catch (e) {
      _token = null;
      _user = null;
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'password': password}),
      );

      final data = json.decode(response.body);
      if (response.statusCode == 200 && data['success']) {
        _token = data['data']['token'];
        _user = data['data']['user'];
        await _storage.write(key: 'jwt', value: _token);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Login error: $e');
      return false;
    }
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    await _storage.delete(key: 'jwt');
    notifyListeners();
  }
}
