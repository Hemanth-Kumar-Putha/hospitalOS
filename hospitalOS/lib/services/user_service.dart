import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/user.dart';
import '../models/user_profile.dart';
import '../models/dashboard_stats.dart';
import '../models/appointment.dart';
import '../models/doctor_availability.dart';
import '../models/doctor_public.dart';
import '../models/doctor.dart';

import 'package:image_picker/image_picker.dart';

class UserService {

  static const String baseUrl =
      'http://127.0.0.1:8000';

  static String formatDoctorName(String name) {
    final cleaned = name
        .trim()
        .replaceFirst(RegExp(r'^(?:dr\.?|doctor)\s+', caseSensitive: false), '')
        .trim();
    if (cleaned.isEmpty) return '';
    return 'Dr. $cleaned';
  }

  static Future<List<User>> getUsers() async {

    final response = await http.get(
      Uri.parse('$baseUrl/users'),
    );

    final data =
        jsonDecode(response.body);

    return data
        .map<User>(
          (e) => User.fromJson(e),
        )
        .toList();
  }

  static Future<void> createUser({
    required String fullName,
    required String username,
    required String password,
    required String role,
    String? phoneNumber,
    String? email,
    Map<String, dynamic>? extraFields,
  }) async {
    final payload = <String, dynamic>{
      'full_name': fullName,
      'username': username,
      'password': password,
      'role': role,
      'phone_number': phoneNumber,
      'email': email,
      if (extraFields != null) ...extraFields,
    };

    final response = await http.post(
      Uri.parse('$baseUrl/users'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(payload),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to create user: ${response.body}',
      );
    }
  }

  static Future<void> deleteUser(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/users/$id'),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to delete user: ${response.body}');
    }
  }
  static Future<Map<String, dynamic>>
  getUser(int id) async {

    final response = await http.get(
      Uri.parse(
        "$baseUrl/users/$id",
      ),
    );

    return jsonDecode(
      response.body,
    );
  }
  static Future<UserProfile>
  getProfile(int userId) async {

    final response = await http.get(
      Uri.parse(
        "$baseUrl/users/$userId",
      ),
    );

    return UserProfile.fromJson(
      jsonDecode(response.body),
    );
  }

  static Future<void> updateProfile(
    int id,
    Map<String, dynamic> data,
  ) async {

    final response = await http.put(
      Uri.parse(
        "$baseUrl/users/$id",
      ),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(data),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to update profile: ${response.body}',
      );
    }
  }
  static Future<DashboardStats>
    getDashboardStats() async {

      final response = await http.get(
        Uri.parse(
          "$baseUrl/dashboard/stats",
        ),
      );

      return DashboardStats.fromJson(
        jsonDecode(response.body),
      );
    }

  static Future<List<Appointment>>
    getAppointments() async {

      final response = await http.get(
        Uri.parse("$baseUrl/appointments"),
      );

      final data =
          jsonDecode(response.body);

      return data
          .map<Appointment>(
            (e) => Appointment.fromJson(e),
          )
          .toList();
    }
  static Future<List<DoctorAvailability>>
    getDoctorAvailability(
      int doctorId,
    ) async {

      final response = await http.get(
        Uri.parse(
          "$baseUrl/doctor-availability/$doctorId",
        ),
      );

      final data =
          jsonDecode(response.body);

      return data
          .map<DoctorAvailability>(
            (e) =>
                DoctorAvailability.fromJson(e),
          )
          .toList();
    }
  static Future<DoctorPublic>
    getDoctor(int doctorId) async {

      final response = await http.get(
        Uri.parse(
          "$baseUrl/doctor/$doctorId",
        ),
      );

      return DoctorPublic.fromJson(
        jsonDecode(response.body),
      );
    }
  static Future<List<Doctor>>
    getDoctors() async {

      final response = await http.get(
        Uri.parse(
          "$baseUrl/doctors",
        ),
      );

      final data =
          jsonDecode(response.body);

      return data
          .map<Doctor>(
            (e) => Doctor.fromJson(e),
          )
          .toList();
    }

    // ...inside the UserService class, alongside your existing methods:

      static Future<void> _uploadPhoto(
        String path,
        XFile imageFile,
      ) async {

        final uri = Uri.parse("$baseUrl$path");

        final request = http.MultipartRequest('POST', uri);

        final bytes = await imageFile.readAsBytes();

        request.files.add(
          http.MultipartFile.fromBytes(
            'file',
            bytes,
            filename: imageFile.name,
          ),
        );

        final streamedResponse = await request.send();
        final response =
            await http.Response.fromStream(streamedResponse);

        if (response.statusCode != 200) {
          throw Exception(
            'Upload failed: ${response.body}',
          );
        }
      }

      static Future<void> uploadDoctorProfilePhoto(
        int doctorId,
        XFile imageFile,
      ) =>
          _uploadPhoto(
            '/doctor/$doctorId/profile-photo',
            imageFile,
          );

      static Future<void> uploadDoctorBannerPhoto(
        int doctorId,
        XFile imageFile,
      ) =>
          _uploadPhoto(
            '/doctor/$doctorId/banner-photo',
            imageFile,
          );

      static Future<void> uploadUserProfilePhoto(
        int userId,
        XFile imageFile,
      ) =>
          _uploadPhoto(
            '/users/$userId/profile-photo',
            imageFile,
          );
  
  static Future<List<Doctor>>
    getFeaturedDoctors() async {

      final response = await http.get(
        Uri.parse(
          "$baseUrl/featured-doctors",
        ),
      );

      final data =
          jsonDecode(response.body);

      return data
          .map<Doctor>(
            (e) => Doctor.fromJson(e),
          )
          .toList();
    }
}