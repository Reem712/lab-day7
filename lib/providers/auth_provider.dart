import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider with ChangeNotifier {
  String? _token;
  Map<String, dynamic> _user = {};

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  bool get isLoggedIn => _token != null;
  String? get token => _token;
  Map<String, dynamic> get user => {..._user};

  // ─── LOGIN ───────────────────────────────────────────────
  Future<void> login(String username, String password) async {
    final response = await _dio.post(
      'https://dummyjson.com/auth/login',
      data: {'username': username, 'password': password},
    );

    if (response.statusCode == 200) {
      _token = response.data['accessToken'] ?? response.data['token'];
      _user = response.data;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userToken', _token!);

      notifyListeners();
    }
  }

  // ─── AUTO LOGIN ──────────────────────────────────────────
  Future<bool> autoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final extractedToken = prefs.getString('userToken');

    if (extractedToken == null || extractedToken.isEmpty) return false;

    _token = extractedToken;
    notifyListeners();
    return true;
  }

  // ─── LOGOUT ──────────────────────────────────────────────
  Future<void> logout() async {
    _token = null;
    _user = {};

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userToken');

    notifyListeners();
  }
}
