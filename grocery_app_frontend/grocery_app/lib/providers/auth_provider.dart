// lib/providers/auth_provider.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../server_config.dart';

class AuthProvider with ChangeNotifier {
  String? _token;
  String? _userId;

  String get _apiUrl => '${ServerConfig.baseUrl}/api/auth';

  bool get isAuth {
    return token != null;
  }

  String? get token {
    if (_token != null) {
      return _token;
    }
    return null;
  }

  String? get userId {
    return _userId;
  }

  Future<void> _authenticate(
    String email,
    String password,
    String urlSegment,
  ) async {
    try {
      final url = Uri.parse('$_apiUrl/$urlSegment');
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 10));

      final responseData = json.decode(response.body);
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(responseData['message'] ?? 'Authentication Failed');
      }

      if (urlSegment == 'login') {
        _token = responseData['token'];
        _userId = responseData['userId'];
        notifyListeners();
        final prefs = await SharedPreferences.getInstance();
        final userData = json.encode({'token': _token, 'userId': _userId});
        prefs.setString('userData', userData);
      }
    } on http.ClientException {
      throw Exception(_unreachableMessage);
    } on TimeoutException {
      throw Exception(_unreachableMessage);
    } catch (error) {
      rethrow;
    }
  }

  String get _unreachableMessage =>
      "Can't reach the server at ${ServerConfig.baseUrl}";

  Future<void> signup(String email, String password) async {
    return _authenticate(email, password, 'register');
  }

  Future<void> login(String email, String password) async {
    return _authenticate(email, password, 'login');
  }

  Future<bool> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('userData')) {
      return false;
    }
    final extractedUserData =
        json.decode(prefs.getString('userData')!) as Map<String, dynamic>;
    _token = extractedUserData['token'];
    _userId = extractedUserData['userId'];
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    _token = null;
    _userId = null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    prefs.remove('userData'); // Keeps the saved server address
  }
}
