import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  static Future<Map<String, dynamic>> login(
    String username,
    String password,
    String portal,
  ) async {

    final response = await http.post(
      Uri.parse(
        'http://127.0.0.1:8000/login',
      ),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'username': username,
        'password': password,
        'portal': portal,
      }),
    );

    return jsonDecode(response.body);
  }
}