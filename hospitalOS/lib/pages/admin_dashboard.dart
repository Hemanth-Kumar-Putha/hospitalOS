import 'package:flutter/material.dart';
import '../services/user_service.dart';
import '../models/dashboard_stats.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() =>
      _AdminDashboardState();
}

class _AdminDashboardState
    extends State<AdminDashboard> {

  late Future<DashboardStats> stats;

  @override
  void initState() {
    super.initState();

    stats =
        UserService.getDashboardStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "HospitalOS Admin",
        ),
      ),

      body: FutureBuilder<DashboardStats>(
        future: stats,

        builder: (context, snapshot) {

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text("Failed to load dashboard"),
            );
          }

          final data = snapshot.data!;

          return Padding(
            padding: const EdgeInsets.all(30),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                const Text(
                  "Welcome Back, Administrator",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  "Hospital Operations Center",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 30),

                Expanded(
                  flex: 2,

                  child: GridView.count(
                    crossAxisCount: 4,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    childAspectRatio: 1.5,

                    children: [

                      DashboardCard(
                        title: "Patients",
                        value: data.patients.toString(),
                        icon: Icons.people,
                      ),

                      DashboardCard(
                        title: "Doctors",
                        value: data.doctors.toString(),
                        icon: Icons.medical_services,
                      ),

                      DashboardCard(
                        title: "Users",
                        value: data.users.toString(),
                        icon: Icons.groups,
                      ),

                      const DashboardCard(
                        title: "Beds",
                        value: "81%",
                        icon: Icons.bed,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Expanded(
                  child: Row(
                    children: [

                      Expanded(
                        child: QuickActionCard(
                          title: "Manage Users",
                          icon: Icons.people_alt,
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              "/users",
                            );
                          },
                        ),
                      ),

                      const SizedBox(width: 20),

                      Expanded(
                        child: QuickActionCard(
                          title: "Appointments",
                          icon: Icons.calendar_month,
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              "/admin-appointments",
                            );
                          },
                        ),
                      ),

                      const SizedBox(width: 20),

                      Expanded(
                        child: QuickActionCard(
                          title: "Inventory",
                          icon: Icons.calendar_month,
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              "/inventory",
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class DashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const DashboardCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        color: const Color(0xFF1C2541),

        borderRadius:
            BorderRadius.circular(20),

        border: Border.all(
          color: const Color(0xFFD4AF37),
        ),

        boxShadow: const [
          BoxShadow(
            blurRadius: 15,
            color: Colors.black38,
          ),
        ],
      ),

      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,

        children: [

          Icon(
            icon,
            size: 40,
            color: const Color(0xFFD4AF37),
          ),

          const SizedBox(height: 12),

          Text(
            value,
            style: const TextStyle(
              fontSize: 36,
              fontWeight:
                  FontWeight.bold,
              color: Color(0xFFD4AF37),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

class QuickActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const QuickActionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,

      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1C2541),

          borderRadius:
              BorderRadius.circular(20),

          border: Border.all(
            color: const Color(0xFFD4AF37),
          ),
        ),

        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,

          children: [

            Icon(
              icon,
              size: 40,
              color: const Color(0xFFD4AF37),
            ),

            const SizedBox(height: 12),

            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}