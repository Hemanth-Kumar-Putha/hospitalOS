import 'package:flutter/material.dart';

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
          children: const [

            DashboardCard(
              title: "Register Patient",
              icon: Icons.person_add,
            ),

            DashboardCard(
              title: "Appointments",
              icon: Icons.calendar_month,
            ),

            DashboardCard(
              title: "Check-In",
              icon: Icons.login,
            ),

            DashboardCard(
              title: "Check-Out",
              icon: Icons.logout,
            ),

            DashboardCard(
              title: "Doctors",
              icon: Icons.medical_services,
            ),

            DashboardCard(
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

  const DashboardCard({
    super.key,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Center(
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [

            Icon(icon,size:60),

            const SizedBox(height:15),

            Text(title),
          ],
        ),
      ),
    );
  }
}