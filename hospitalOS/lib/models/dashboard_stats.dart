class DashboardStats {
  final int users;
  final int doctors;
  final int patients;

  DashboardStats({
    required this.users,
    required this.doctors,
    required this.patients,
  });

  factory DashboardStats.fromJson(
      Map<String, dynamic> json) {
    return DashboardStats(
      users: json["users"],
      doctors: json["doctors"],
      patients: json["patients"],
    );
  }
}