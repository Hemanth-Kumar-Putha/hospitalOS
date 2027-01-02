class ScheduleBlock {
  final int id;
  final int doctorId;
  final String title;
  final String blockType; // available | busy | break | surgery | rounds
  final DateTime startUtc;
  final DateTime endUtc;
  final int slotMinutes;
  final String notes;

  ScheduleBlock({
    required this.id,
    required this.doctorId,
    required this.title,
    required this.blockType,
    required this.startUtc,
    required this.endUtc,
    required this.slotMinutes,
    required this.notes,
  });

  factory ScheduleBlock.fromJson(Map<String, dynamic> json) {
    return ScheduleBlock(
      id: json['id'],
      doctorId: json['doctor_id'],
      title: json['title'] ?? 'Available',
      blockType: (json['block_type'] ?? 'available').toString().toLowerCase(),
      startUtc: DateTime.parse(json['start_utc']).toUtc(),
      endUtc: DateTime.parse(json['end_utc']).toUtc(),
      slotMinutes: json['slot_minutes'] ?? 30,
      notes: json['notes'] ?? '',
    );
  }
}

class CalendarAppointment {
  final int id;
  final int doctorId;
  final String doctorName;
  final int? patientId;
  final String patientName;
  final String patientPhone;
  final bool isWalkIn;
  final DateTime startUtc;
  final DateTime endUtc;
  final int durationMinutes;
  final String status;
  final String notes;
  final String bookedBy;

  CalendarAppointment({
    required this.id,
    required this.doctorId,
    required this.doctorName,
    required this.patientId,
    required this.patientName,
    required this.patientPhone,
    required this.isWalkIn,
    required this.startUtc,
    required this.endUtc,
    required this.durationMinutes,
    required this.status,
    required this.notes,
    required this.bookedBy,
  });

  factory CalendarAppointment.fromJson(Map<String, dynamic> json) {
    return CalendarAppointment(
      id: json['id'],
      doctorId: json['doctor_id'],
      doctorName: json['doctor_name'] ?? '',
      patientId: json['patient_id'],
      patientName: json['patient_name'] ?? 'Walk-in Patient',
      patientPhone: json['patient_phone'] ?? '',
      isWalkIn: json['is_walk_in'] ?? false,
      startUtc: DateTime.parse(json['start_utc']).toUtc(),
      endUtc: DateTime.parse(json['end_utc']).toUtc(),
      durationMinutes: json['duration_minutes'] ?? 30,
      status: json['status'] ?? 'Scheduled',
      notes: json['notes'] ?? '',
      bookedBy: json['booked_by'] ?? '',
    );
  }
}

class DoctorScheduleSummary {
  final int doctorId;
  final String fullName;
  final String designation;
  final String department;
  final String specialization;
  final List<ScheduleBlock> blocks;
  final List<CalendarAppointment> appointments;

  DoctorScheduleSummary({
    required this.doctorId,
    required this.fullName,
    required this.designation,
    required this.department,
    required this.specialization,
    required this.blocks,
    required this.appointments,
  });

  factory DoctorScheduleSummary.fromJson(Map<String, dynamic> json) {
    return DoctorScheduleSummary(
      doctorId: json['doctor_id'],
      fullName: json['full_name'] ?? '',
      designation: json['designation'] ?? '',
      department: json['department'] ?? '',
      specialization: json['specialization'] ?? '',
      blocks: (json['blocks'] as List? ?? [])
          .map((e) => ScheduleBlock.fromJson(e))
          .toList(),
      appointments: (json['appointments'] as List? ?? [])
          .map((e) => CalendarAppointment.fromJson(e))
          .toList(),
    );
  }
}
