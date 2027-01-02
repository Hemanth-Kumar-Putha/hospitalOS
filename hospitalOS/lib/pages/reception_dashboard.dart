import 'package:flutter/material.dart';

import 'reception_schedule_page.dart';

class ReceptionDashboard extends StatelessWidget {
  const ReceptionDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Reception Portal",
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(30),
        child: GridView.count(
          crossAxisCount: 3,
          children: [
            const DashboardCard(
              title: "Register Patient",
              icon: Icons.person_add,
            ),
            DashboardCard(
              title: "Appointments & Schedules",
              icon: Icons.calendar_month,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ReceptionSchedulePage(),
                  ),
                );
              },
            ),
            const DashboardCard(
              title: "Check-In",
              icon: Icons.login,
            ),
            const DashboardCard(
              title: "Check-Out",
              icon: Icons.logout,
            ),
            DashboardCard(
              title: "Doctor Availability",
              icon: Icons.medical_services,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ReceptionSchedulePage(),
                  ),
                );
              },
            ),
            const DashboardCard(
              title: "Billing",
              icon: Icons.receipt,
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback? onTap;

  const DashboardCard({
    super.key,
    required this.title,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 60),
              const SizedBox(height: 15),
              Text(title),
            ],
          ),
        ),
      ),
    );
  }
}