import 'package:flutter/material.dart';
import '../services/session_manager.dart';
import '../models/user_profile.dart';
import '../services/profile_service.dart';
import '../services/user_service.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  String getBackgroundImage(String role) {

    switch(role) {

      case "Doctor":
        return "assets/images/doctor_bg.jpg";

      case "Admin":
        return "assets/images/admin_bg.jpg";

      case "Receptionist":
        return "assets/images/reception_bg.jpg";

      case "Pharmacist":
        return "assets/images/pharmacy_bg.jpg";

      case "Patient":
        return "assets/images/patient_bg.jpg";

      default:
        return "assets/images/hospital1.jpg";
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "My Profile",
        ),
      ),

      body: Stack(
        children: [

          Positioned.fill(
            child: Image.asset(
              getBackgroundImage(
                SessionManager.role ?? "",
              ),
              fit: BoxFit.cover,
            ),
          ),

          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.75),
            ),
          ),

          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(40),

              child: Column(
                children: [

                  Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      Expanded(
                        flex: 3,

                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,

                          children: [

                            Text(
                              SessionManager.username ?? "",
                              style: const TextStyle(
                                fontSize: 42,
                                fontWeight:
                                    FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),

                            const SizedBox(
                              height: 10,
                            ),

                            Text(
                              SessionManager.role ?? "",
                              style: const TextStyle(
                                fontSize: 20,
                                color:
                                    Colors.white70,
                              ),
                            ),

                            const SizedBox(
                              height: 40,
                            ),

                            const Divider(
                              color: Colors.white24,
                            ),

                            const SizedBox(
                              height: 20,
                            ),

                            _profileRow(
                              "Employee ID",
                              "Not Set Yet",
                            ),

                            _profileRow(
                              "Department",
                              "Not Set Yet",
                            ),

                            _profileRow(
                              "Designation",
                              "Not Set Yet",
                            ),

                            _profileRow(
                              "Experience",
                              "Not Set Yet",
                            ),

                            _profileRow(
                              "Phone",
                              "Not Set Yet",
                            ),

                            _profileRow(
                              "Email",
                              "Not Set Yet",
                            ),

                            _profileRow(
                              "Emergency Contact",
                              "Not Set Yet",
                            ),

                            _profileRow(
                              "Blood Group",
                              "Not Set Yet",
                            ),

                            _profileRow(
                              "Height",
                              "Not Set Yet",
                            ),

                            _profileRow(
                              "Weight",
                              "Not Set Yet",
                            ),

                            _profileRow(
                              "Primary Role",
                              "Not Set Yet",
                            ),

                            _profileRow(
                              "Secondary Roles",
                              "Not Set Yet",
                            ),

                            _profileRow(
                              "Responsibilities",
                              "Not Set Yet",
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        width: 60,
                      ),

                      Column(
                        children: [

                          const CircleAvatar(
                            radius: 90,
                            backgroundColor:
                                Color(0xff1C2541),

                            child: Icon(
                              Icons.person,
                              size: 90,
                              color: Colors.white,
                            ),
                          ),

                          const SizedBox(
                            height: 20,
                          ),

                          ElevatedButton.icon(
                            onPressed: () {

                            },
                            icon: const Icon(
                              Icons.edit,
                            ),
                            label: const Text(
                              "Edit Profile",
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _profileRow(
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 12,
      ),

      child: Row(
        children: [

          SizedBox(
            width: 220,
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
          ),

          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight:
                    FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

