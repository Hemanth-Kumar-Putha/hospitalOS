import 'package:flutter/material.dart';

class PharmacyDashboard extends StatelessWidget {
  const PharmacyDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Pharmacy Portal",
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(30),
        child: GridView.count(
          crossAxisCount: 3,
          children: const [

            DashboardCard(
              title: "Inventory",
              icon: Icons.inventory,
            ),

            DashboardCard(
              title: "Dispense Medicine",
              icon: Icons.medication,
            ),

            DashboardCard(
              title: "Prescriptions",
              icon: Icons.description,
            ),

            DashboardCard(
              title: "Suppliers",
              icon: Icons.local_shipping,
            ),

            DashboardCard(
              title: "Stock Alerts",
              icon: Icons.warning,
            ),

            DashboardCard(
              title: "Reports",
              icon: Icons.bar_chart,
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