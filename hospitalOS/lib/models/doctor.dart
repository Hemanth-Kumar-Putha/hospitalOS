class Doctor {

  final int id;

  final String fullName;

  final String designation;

  final String department;

  final String specialization;

  final String? profilePhoto;

  final String bio;

  Doctor({
    required this.id,
    required this.fullName,
    required this.designation,
    required this.department,
    required this.specialization,
    this.profilePhoto,
    this.bio = "",
  });

  factory Doctor.fromJson(
    Map<String,dynamic> json,
  ) {

    return Doctor(
      id: json["id"],

      fullName:
          json["full_name"] ?? "",

      designation:
          json["designation"] ?? "",

      department:
          json["department"] ?? "",

      specialization:
          json["specialization"] ?? "",

      profilePhoto:
          json["profile_photo"],

      bio:
          json["bio"] ?? "",
    );
  }
}