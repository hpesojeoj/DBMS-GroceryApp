// lib/server_config.dart
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the backend is running. Can be changed from the login screen, because
/// a phone has to use the address of the computer that runs the backend.
class ServerConfig {
  static const _prefsKey = 'serverUrl';

  // Set at build time with: flutter build apk --dart-define=API_URL=https://...
  static const _builtInUrl = String.fromEnvironment('API_URL');

  static String _baseUrl = _defaultUrl;

  static String get _defaultUrl {
    if (_builtInUrl.isNotEmpty) return _builtInUrl;
    // The Android emulator reaches the computer it runs on through 10.0.2.2
    final isAndroid =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    return isAndroid ? 'http://10.0.2.2:5000' : 'http://localhost:5000';
  }

  static String get baseUrl => _baseUrl;

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _baseUrl = prefs.getString(_prefsKey) ?? _defaultUrl;
  }

  static Future<void> save(String url) async {
    _baseUrl = url;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, url);
  }

  /// Turns what the user typed into a full URL, or returns null if it isn't a
  /// valid address. "192.168.1.20" becomes "http://192.168.1.20:5000".
  static String? parse(String input) {
    final text = input.trim();
    final hasScheme = text.contains('://');
    final uri = Uri.tryParse(hasScheme ? text : 'http://$text');
    if (uri == null ||
        !(uri.isScheme('http') || uri.isScheme('https')) ||
        !RegExp(r'^[A-Za-z0-9.-]+$').hasMatch(uri.host)) {
      return null;
    }
    final port = uri.hasPort
        ? ':${uri.port}'
        : hasScheme
        ? ''
        : ':5000';
    return '${uri.scheme}://${uri.host}$port';
  }
}
