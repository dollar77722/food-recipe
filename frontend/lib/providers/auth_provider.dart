import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider with ChangeNotifier {
  String? _token;
  String? _role;
  String? _userId;
  String? _name;
  String? _email;

  String? get token => _token;
  String? get role => _role;
  String? get userId => _userId;
  String? get name => _name;
  String? get email => _email;

  bool get isAuth => _token != null;

  Future<void> signup(String name, String email, String password) async {
    final url = Uri.parse(
      'http://localhost:5000/api/auth/signup',
    ); // Use 10.0.2.2 for Android emulator
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'name': name, 'email': email, 'password': password}),
      );

      final responseData = json.decode(response.body);
      if (response.statusCode != 201) {
        throw Exception(responseData['message']);
      }

      _token = responseData['token'];
      _role = responseData['role'];
      _userId = responseData['_id'];
      _name = responseData['name'];
      _email = responseData['email'];

      notifyListeners();
      await _saveDataToStorage();
    } catch (error) {
      rethrow;
    }
  }

  Future<void> login(String email, String password) async {
    final url = Uri.parse(
      'http://localhost:5000/api/auth/signin',
    ); // Use 10.0.2.2 for Android emulator
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'password': password}),
      );

      final responseData = json.decode(response.body);
      if (response.statusCode != 200) {
        throw Exception(responseData['message']);
      }

      _token = responseData['token'];
      _role = responseData['role'];
      _userId = responseData['_id'];

      notifyListeners();
      await _saveDataToStorage();
    } catch (error) {
      rethrow;
    }
  }

  Future<void> logout() async {
    _token = null;
    _role = null;
    _userId = null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    prefs.clear();
  }

  Future<void> _saveDataToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    if (_token != null) {
      prefs.setString('token', _token!);
      prefs.setString('role', _role!);
      prefs.setString('userId', _userId!);
      if (_name != null) {
        prefs.setString('name', _name!);
      }
      if (_email != null) {
        prefs.setString('email', _email!);
      }
    }
  }

  Future<bool> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('token')) {
      return false;
    }
    _token = prefs.getString('token');
    _role = prefs.getString('role');
    _userId = prefs.getString('userId');
    _name = prefs.getString('name');
    _email = prefs.getString('email');
    notifyListeners();
    return true;
  }
}
