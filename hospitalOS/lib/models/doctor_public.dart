class DoctorPublic {

  final int id;
  final String fullName;

  final String specialization;
  final String department;

  final int experienceYears;

  final double consultationFee;

  final String bio;
  final String education;

  final String? profilePhoto;
  final String? bannerPhoto;

  DoctorPublic({
    required this.id,
    required this.fullName,
    required this.specialization,
    required this.department,
    required this.experienceYears,
    required this.consultationFee,
    required this.bio,
    required this.education,
    this.profilePhoto,
    this.bannerPhoto,
  });

  factory DoctorPublic.fromJson(
    Map<String,dynamic> json,
  ) {
    return DoctorPublic(
      id: json["id"],
      fullName: json["full_name"] ?? "",
      specialization: json["specialization"] ?? "",
      department: json["department"] ?? "",
      experienceYears:
          json["experience_years"] ?? 0,
      consultationFee:
          (json["consultation_fee"] ?? 0)
              .toDouble(),
      bio: json["bio"] ?? "",
      education:
          json["education"] ?? "",
      profilePhoto: json["profile_photo"],
      bannerPhoto: json["banner_photo"],
    );
  }
}