class Appointment {
  final int id;
  final String patientName;
  final String doctorName;
  final String appointmentTime;
  final String status;
  final String notes;

  Appointment({
    required this.id,
    required this.patientName,
    required this.doctorName,
    required this.appointmentTime,
    required this.status,
    required this.notes,
  });

  factory Appointment.fromJson(
      Map<String, dynamic> json) {
    return Appointment(
      id: json["id"],
      patientName: json["patient_name"] ?? "",
      doctorName: json["doctor_name"] ?? "",
      appointmentTime:
          json["appointment_time"] ?? "",
      status: json["status"] ?? "",
      notes: json["notes"] ?? "",
    );
  }
}