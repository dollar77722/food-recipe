import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AdminProvider with ChangeNotifier {
  final String? authToken;
  List<dynamic> _users = [];

  Map<String, int> _stats = {'users': 0, 'recipes': 0, 'reviews': 0};

  AdminProvider(this.authToken, this._users);

  List<dynamic> get users {
    return [..._users];
  }

  Map<String, int> get stats {
    return {..._stats};
  }

  Future<void> fetchStats() async {
    final url = Uri.parse('http://localhost:5000/api/admin/stats');
    try {
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $authToken'},
      );
      final extractedData = json.decode(response.body) as Map<String, dynamic>;
      _stats['users'] = extractedData['users'];
      _stats['recipes'] = extractedData['recipes'];
      _stats['reviews'] = extractedData['reviews'];
      notifyListeners();
    } catch (error) {
      rethrow;
    }
  }

  Future<void> fetchUsers() async {
    final url = Uri.parse('http://localhost:5000/api/admin/users');
    try {
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $authToken'},
      );
      final extractedData = json.decode(response.body) as List<dynamic>;
      _users = extractedData;
      notifyListeners();
    } catch (error) {
      rethrow;
    }
  }

  Future<void> addUser(
    String name,
    String email,
    String password,
    String role,
  ) async {
    final url = Uri.parse('http://localhost:5000/api/admin/users');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $authToken',
        },
        body: json.encode({
          'name': name,
          'email': email,
          'password': password,
          'role': role,
        }),
      );

      if (response.statusCode >= 400) {
        throw Exception('Could not add user.');
      }

      final newUser = json.decode(response.body);
      _users.add(newUser);
      notifyListeners();
    } catch (error) {
      rethrow;
    }
  }

  Future<void> deleteUser(String id) async {
    final url = Uri.parse('http://localhost:5000/api/admin/users/$id');
    try {
      final response = await http.delete(
        url,
        headers: {'Authorization': 'Bearer $authToken'},
      );
      if (response.statusCode >= 400) {
        throw Exception('Could not delete user.');
      }
      _users.removeWhere((user) => user['_id'] == id);
      notifyListeners();
    } catch (error) {
      rethrow;
    }
  }

  Future<void> updateUser(
    String id,
    String name,
    String email,
    String role,
  ) async {
    final url = Uri.parse('http://localhost:5000/api/admin/users/$id');
    print('Updating user at: $url');
    print('Token: $authToken');
    print('Body: ${json.encode({'name': name, 'email': email, 'role': role})}');
    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $authToken',
        },
        body: json.encode({'name': name, 'email': email, 'role': role}),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode >= 400) {
        throw Exception('Could not update user: ${response.body}');
      }

      final updatedUser = json.decode(response.body);
      final userIndex = _users.indexWhere((user) => user['_id'] == id);
      if (userIndex >= 0) {
        _users[userIndex] = updatedUser;
        notifyListeners();
      }
    } catch (error) {
      print('Error updating user: $error');
      rethrow;
    }
  }
}
