import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/profile.dart';

class ProfileService {

  static Future<Profile> getProfile(
      int userId) async {

    final response = await http.get(
      Uri.parse(
        "http://127.0.0.1:8000/users/$userId",
      ),
    );

    return Profile.fromJson(
      jsonDecode(response.body),
    );
  }
}