class Profile {

  final int id;

  final String fullName;
  final String username;
  final String role;

  final String? designation;
  final String? department;

  final String? phoneNumber;
  final String? email;

  final String? bloodGroup;

  final double? heightCm;
  final double? weightKg;

  final String? primaryRole;
  final String? secondaryRoles;

  final String? responsibilities;

  Profile({
    required this.id,
    required this.fullName,
    required this.username,
    required this.role,
    this.designation,
    this.department,
    this.phoneNumber,
    this.email,
    this.bloodGroup,
    this.heightCm,
    this.weightKg,
    this.primaryRole,
    this.secondaryRoles,
    this.responsibilities,
  });

  factory Profile.fromJson(
      Map<String, dynamic> json) {

    return Profile(
      id: json["id"],
      fullName: json["full_name"] ?? "",
      username: json["username"] ?? "",
      role: json["role"] ?? "",

      designation: json["designation"],
      department: json["department"],

      phoneNumber: json["phone_number"],
      email: json["email"],

      bloodGroup: json["blood_group"],

      heightCm:
          json["height_cm"]?.toDouble(),

      weightKg:
          json["weight_kg"]?.toDouble(),

      primaryRole:
          json["primary_role"],

      secondaryRoles:
          json["secondary_roles"],

      responsibilities:
          json["responsibilities"],
    );
  }
}