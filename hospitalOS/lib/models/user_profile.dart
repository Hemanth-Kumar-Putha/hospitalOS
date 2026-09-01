class UserProfile {

  final int id;
  final String fullName;
  final String username;
  final String role;

  final String? designation;
  final String? department;

  final String? email;
  final String? phoneNumber;

  final String? bloodGroup;

  final String? primaryRole;
  final String? secondaryRoles;

  final String? responsibilities;

  final String? gender;
  final String? dateOfBirth;
  final String? address;
  final String? emergencyContact;
  final String? joiningDate;
  final String? accountStatus;
  final String? specialization;
  final String? profilePhoto;
  final String? employeeId;

  UserProfile({
    required this.id,
    required this.fullName,
    required this.username,
    required this.role,

    this.designation,
    this.department,

    this.email,
    this.phoneNumber,

    this.bloodGroup,

    this.primaryRole,
    this.secondaryRoles,

    this.responsibilities,

    this.gender,
    this.dateOfBirth,
    this.address,
    this.emergencyContact,
    this.joiningDate,
    this.accountStatus,
    this.specialization,
    this.profilePhoto,
    this.employeeId,
  });

  factory UserProfile.fromJson(
    Map<String,dynamic> json,
  ) {

    return UserProfile(
      id: json["id"],
      fullName: json["full_name"],
      username: json["username"],
      role: json["role"],

      designation: json["designation"],
      department: json["department"],

      email: json["email"],
      phoneNumber: json["phone_number"],

      bloodGroup: json["blood_group"],

      primaryRole: json["primary_role"],
      secondaryRoles: json["secondary_roles"],

      responsibilities:
          json["responsibilities"],
      
      gender: json["gender"],
      dateOfBirth: json["date_of_birth"]?.toString(),
      address: json["address"],
      emergencyContact: json["emergency_contact"],
      joiningDate: json["joining_date"]?.toString(),
      accountStatus: json["account_status"],
      specialization: json["specialization"],
      profilePhoto: json["profile_photo"],
      employeeId: json["employee_id"],
    );
  }
}