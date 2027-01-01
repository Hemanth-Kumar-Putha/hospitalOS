class User {
  final int id;

  final String fullName;
  final String username;
  final String role;

  final String? phoneNumber;
  final String? email;
  final String? employeeId;

  User({
    required this.id,
    required this.fullName,
    required this.username,
    required this.role,
    this.phoneNumber,
    this.email,
    this.employeeId,
  });

  factory User.fromJson(
    Map<String, dynamic> json,
  ) {
    return User(
      id: json['id'],

      fullName:
          json['full_name'] ?? "",

      username:
          json['username'] ?? "",

      role:
          json['role'] ?? "",

      phoneNumber:
          json['phone_number'],

      email:
          json['email'],

      employeeId:
          json['employee_id'],
    );
  }
}