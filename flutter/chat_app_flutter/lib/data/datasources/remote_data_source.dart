import 'dart:convert';

import 'package:chat_app_flutter/domain/entities/UIUser.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';

class UserRemoteDataSource {
  final String baseUrl;
  UserRemoteDataSource({required this.baseUrl});

  Future<String?> generateNewFcmToken() async {
    print('hello');
    String? newToken = await FirebaseMessaging.instance.getToken();
    print("New FCM Token generated: $newToken");
    return newToken;
  }

  Future<UserModel> login(String username, String password) async {
    // Generate a fresh token for this login
    String? fcmToken = await generateNewFcmToken();

    final url = Uri.parse('$baseUrl/api/users/login');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'password': password,
        'fcmToken': fcmToken,
      }),
    );

    if (response.statusCode == 200) {
      print('login done');
      final data = jsonDecode(response.body);
      return UserModel.fromJson(data);
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Login failed');
    }
  }

  Future<List<UIUser>> getAllUser() async {
    final url = Uri.parse('$baseUrl/api/users/all');
    final response = await http.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      // Convert each API user to UIUser
      return data.map((json) => UIUser.fromJson(json)).toList();
    } else {
      throw Exception('Failed to fetch users');
    }
  }
}
