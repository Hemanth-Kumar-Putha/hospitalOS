import 'package:flutter/material.dart';

import '../services/session_manager.dart';
import '../services/user_service.dart';
import 'doctor_public_profile_page.dart';
import 'doctor_schedule_page.dart';
import 'profile_page.dart';

class DoctorDashboard extends StatelessWidget {
  const DoctorDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Doctor Dashboard"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.stretch,

          children: [

            Text(
              "Welcome, ${UserService.formatDoctorName(SessionManager.username ?? '')}",
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.calendar_month,
                  color: Color(0xFF4EA8DE),
                ),
                title: const Text(
                  "My Schedule & Universal Calendar",
                ),
                subtitle: const Text(
                  "Manage hourly & minute-level availability in UTC and view appointments",
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DoctorSchedulePage(
                        doctorId: SessionManager.userId,
                        doctorName: SessionManager.username,
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.badge_outlined,
                ),
                title: const Text(
                  "My Public Profile",
                ),
                subtitle: const Text(
                  "Edit your photo, banner, bio, and specialization",
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                ),
                onTap: () {

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          DoctorPublicProfilePage(
                        doctorId:
                            SessionManager.userId!,
                        isOwnProfile: true,
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.person_outline,
                ),
                title: const Text(
                  "Account Settings",
                ),
                subtitle: const Text(
                  "Phone, email, address, emergency contact",
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                ),
                onTap: () {

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const ProfilePage(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}