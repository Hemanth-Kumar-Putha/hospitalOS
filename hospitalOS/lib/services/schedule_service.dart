import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/schedule_models.dart';
import 'user_service.dart';

class ScheduleService {
  static String get baseUrl => UserService.baseUrl;

  static String formatUtcDate(DateTime dt) {
    final utc = dt.toUtc();
    final y = utc.year.toString().padLeft(4, '0');
    final m = utc.month.toString().padLeft(2, '0');
    final d = utc.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String formatUtcHm(DateTime dt) {
    final utc = dt.toUtc();
    final h = utc.hour.toString().padLeft(2, '0');
    final m = utc.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String formatUtcDateTime(DateTime dt) {
    return '${formatUtcDate(dt)} ${formatUtcHm(dt)} UTC';
  }

  static String formatLocalDate(DateTime dt) {
    final local = dt.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String formatLocalHm(DateTime dt) {
    final local = dt.toLocal();
    final h = local.hour.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static Future<DateTime> getUniversalTime() async {
    final response = await http.get(Uri.parse('$baseUrl/universal-time'));
    if (response.statusCode != 200) {
      return DateTime.now().toUtc();
    }
    final data = jsonDecode(response.body);
    return DateTime.parse(data['utc_now']).toUtc();
  }

  static Future<({List<ScheduleBlock> blocks, List<CalendarAppointment> appointments})>
      getDoctorSchedule({
    required int doctorId,
    DateTime? dateUtc,
    DateTime? startUtc,
    DateTime? endUtc,
  }) async {
    final params = <String, String>{};
    if (startUtc != null && endUtc != null) {
      params['start_utc'] = startUtc.toUtc().toIso8601String();
      params['end_utc'] = endUtc.toUtc().toIso8601String();
    } else if (dateUtc != null) {
      params['date'] = formatUtcDate(dateUtc);
    }

    final uri = Uri.parse('$baseUrl/doctors/$doctorId/schedule')
        .replace(queryParameters: params.isEmpty ? null : params);
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Failed to load schedule: ${response.body}');
    }
    final data = jsonDecode(response.body);
    return (
      blocks: (data['blocks'] as List? ?? [])
          .map((e) => ScheduleBlock.fromJson(e))
          .toList(),
      appointments: (data['appointments'] as List? ?? [])
          .map((e) => CalendarAppointment.fromJson(e))
          .toList(),
    );
  }

  static Future<ScheduleBlock> createScheduleBlock({
    required int doctorId,
    required String title,
    required String blockType,
    required DateTime startUtc,
    required DateTime endUtc,
    required int slotMinutes,
    String notes = '',
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/doctors/$doctorId/schedule'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'title': title,
        'block_type': blockType,
        'start_utc': startUtc.toUtc().toIso8601String(),
        'end_utc': endUtc.toUtc().toIso8601String(),
        'slot_minutes': slotMinutes,
        'notes': notes,
      }),
    );
    if (response.statusCode != 200) {
      throw Exception(_extractError(response.body));
    }
    return ScheduleBlock.fromJson(jsonDecode(response.body));
  }

  static Future<ScheduleBlock> updateScheduleBlock({
    required int blockId,
    required String title,
    required String blockType,
    required DateTime startUtc,
    required DateTime endUtc,
    required int slotMinutes,
    String notes = '',
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/doctors/schedule/$blockId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'title': title,
        'block_type': blockType,
        'start_utc': startUtc.toUtc().toIso8601String(),
        'end_utc': endUtc.toUtc().toIso8601String(),
        'slot_minutes': slotMinutes,
        'notes': notes,
      }),
    );
    if (response.statusCode != 200) {
      throw Exception(_extractError(response.body));
    }
    return ScheduleBlock.fromJson(jsonDecode(response.body));
  }

  static Future<void> deleteScheduleBlock(int blockId) async {
    final response =
        await http.delete(Uri.parse('$baseUrl/doctors/schedule/$blockId'));
    if (response.statusCode != 200) {
      throw Exception(_extractError(response.body));
    }
  }

  static Future<int> createBulkScheduleBlocks({
    required int doctorId,
    required String title,
    required String blockType,
    required DateTime startDateUtc,
    required DateTime endDateUtc,
    required String startHhmm,
    required String endHhmm,
    required int slotMinutes,
    required String repeatMode,
    List<int>? weekdays,
    String notes = '',
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/doctors/$doctorId/schedule/bulk'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'title': title,
        'block_type': blockType,
        'start_date': formatUtcDate(startDateUtc),
        'end_date': formatUtcDate(endDateUtc),
        'start_hhmm': startHhmm,
        'end_hhmm': endHhmm,
        'slot_minutes': slotMinutes,
        'repeat_mode': repeatMode,
        'weekdays': weekdays,
        'notes': notes,
      }),
    );
    if (response.statusCode != 200) {
      throw Exception(_extractError(response.body));
    }
    final data = jsonDecode(response.body);
    return data['created_count'] ?? 0;
  }

  static Future<List<ScheduleBlock>> getDoctorPublicSchedule(int doctorId) async {
    final response =
        await http.get(Uri.parse('$baseUrl/doctors/$doctorId/public-schedule'));
    if (response.statusCode != 200) {
      throw Exception('Failed to load consultation timings: ${response.body}');
    }
    final data = jsonDecode(response.body) as List;
    return data.map((e) => ScheduleBlock.fromJson(e)).toList();
  }

  static Future<List<DoctorScheduleSummary>> getReceptionAvailability({
    required DateTime dateUtc,
    int? doctorId,
  }) async {
    final params = <String, String>{'date': formatUtcDate(dateUtc)};
    if (doctorId != null) {
      params['doctor_id'] = doctorId.toString();
    }
    final uri = Uri.parse('$baseUrl/reception/availability')
        .replace(queryParameters: params);
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Failed to load availability: ${response.body}');
    }
    final data = jsonDecode(response.body);
    return (data['doctors'] as List? ?? [])
        .map((e) => DoctorScheduleSummary.fromJson(e))
        .toList();
  }

  static Future<void> bookAppointment({
    required int doctorId,
    required DateTime startUtc,
    required int durationMinutes,
    int? patientId,
    String? patientName,
    String patientPhone = '',
    bool isWalkIn = true,
    String notes = '',
    String bookedBy = 'Reception',
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/appointments/book'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'doctor_id': doctorId,
        'start_utc': startUtc.toUtc().toIso8601String(),
        'duration_minutes': durationMinutes,
        'patient_id': patientId,
        'patient_name': patientName,
        'patient_phone': patientPhone,
        'is_walk_in': isWalkIn,
        'notes': notes,
        'booked_by': bookedBy,
      }),
    );
    if (response.statusCode != 200) {
      throw Exception(_extractError(response.body));
    }
  }

  static Future<void> updateAppointmentStatus({
    required int appointmentId,
    required String status,
  }) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/appointments/$appointmentId/status'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'status': status}),
    );
    if (response.statusCode != 200) {
      throw Exception(_extractError(response.body));
    }
  }

  static String _extractError(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map && decoded['detail'] != null) {
        return decoded['detail'].toString();
      }
    } catch (_) {}
    return body;
  }
}
