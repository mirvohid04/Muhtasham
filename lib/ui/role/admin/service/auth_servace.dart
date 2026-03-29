import 'dart:convert';

import 'package:http/http.dart' as http;

class AuthService {
  static const String baseUrl = 'https://wai-nonappropriable-hamza.ngrok-free.dev';

  Future<Map<String, dynamic>> adminSignIn({
    required String username,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/api/auth/sign-in/admin');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);
    return data;
  }
}