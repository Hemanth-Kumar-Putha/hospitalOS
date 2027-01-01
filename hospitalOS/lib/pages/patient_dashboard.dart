import 'package:flutter/material.dart';

class PatientDashboard extends StatelessWidget {
  const PatientDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Patient Portal"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(30),
        child: GridView.count(
          crossAxisCount: 3,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
          children: const [

            DashboardCard(
              title: "Appointments",
              icon: Icons.calendar_month,
            ),

            DashboardCard(
              title: "Medical Records",
              icon: Icons.description,
            ),

            DashboardCard(
              title: "Prescriptions",
              icon: Icons.medication,
            ),

            DashboardCard(
              title: "Bills",
              icon: Icons.receipt_long,
            ),

            DashboardCard(
              title: "Doctors",
              icon: Icons.medical_services,
            ),

            DashboardCard(
              title: "Profile",
              icon: Icons.person,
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

            Icon(
              icon,
              size: 60,
            ),

            const SizedBox(height: 15),

            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}