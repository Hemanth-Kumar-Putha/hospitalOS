class DoctorAvailability {
  final int id;
  final String dayOfWeek;
  final String startTime;
  final String endTime;
  final int slotDuration;
  final int maxPatients;

  DoctorAvailability({
    required this.id,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.slotDuration,
    required this.maxPatients,
  });

  factory DoctorAvailability.fromJson(
    Map<String, dynamic> json,
  ) {
    return DoctorAvailability(
      id: json["id"],
      dayOfWeek: json["day_of_week"],
      startTime: json["start_time"],
      endTime: json["end_time"],
      slotDuration: json["slot_duration"],
      maxPatients: json["max_patients"],
    );
  }
}