import 'package:flutter/material.dart';
import '../widgets/app_navbar.dart';
import '../widgets/portalcard.dart';
import '../services/auth_service.dart';
import '../services/session_manager.dart';

class PortalSelectionPage extends StatelessWidget {
  const PortalSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
      if (SessionManager.loggedIn) {

    WidgetsBinding.instance
        .addPostFrameCallback((_) {

      Navigator.pushReplacementNamed(
        context,
        "/admin",
      );
    });

    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
    return Scaffold(
      body: Column(
        children: [

          AppNavbar(
            loggedIn: SessionManager.loggedIn,
          ),

          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(
                    "assets/images/hospital3.jpg",
                  ),
                  fit: BoxFit.cover,
                ),
              ),

              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    children: [

                      const Text(
                        "Choose Your Portal",
                        style: TextStyle(
                          fontSize: 56,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        "HospitalOS Access Center",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 20,
                        ),
                      ),

                      const SizedBox(height: 60),

                      Wrap(
                        spacing: 30,
                        runSpacing: 30,
                        alignment: WrapAlignment.center,

                        children: [

                          PortalCard(
                            title: "Patient",
                            subtitle:
                                "Appointments\nMedical Records",
                            icon: Icons.person,
                            onTap: () {
                              _showLoginDialog(
                                context,
                                "Patient",
                              );
                            },
                          ),

                          PortalCard(
                            title: "Doctor",
                            subtitle:
                                "Schedules\nPatients",
                            icon: Icons.medical_services,
                            onTap: () {
                              _showLoginDialog(
                                context,
                                "Doctor",
                              );
                            },
                          ),

                          PortalCard(
                            title: "Reception",
                            subtitle:
                                "Check-in\nRegistration",
                            icon: Icons.support_agent,
                            onTap: () {
                              _showLoginDialog(
                                context,
                                "Receptionist",
                              );
                            },
                          ),

                          PortalCard(
                            title: "Pharmacy",
                            subtitle:
                                "Inventory\nMedicines",
                            icon: Icons.local_pharmacy,
                            onTap: () {
                              _showLoginDialog(
                                context,
                                "Pharmacist",
                              );
                            },
                          ),

                          PortalCard(
                            title: "Administrator",
                            subtitle: "ERP\nDigital Twin",
                            icon: Icons.admin_panel_settings,
                            onTap: () {
                              _showLoginDialog(
                                context,
                                "Admin",
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  void _showLoginDialog(
    BuildContext context,
    String role,
  ) {

    final usernameController =
        TextEditingController();

    final passwordController =
        TextEditingController();

    showDialog(
      context: context,
      builder: (context) {

        return AlertDialog(

          title: Text(
            "$role Login",
          ),

          content: SizedBox(
            width: 350,

            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                TextField(
                  controller:
                      usernameController,
                  decoration:
                      const InputDecoration(
                    labelText: "Username",
                  ),
                ),

                const SizedBox(
                  height: 15,
                ),

                TextField(
                  controller:
                      passwordController,
                  obscureText: true,
                  decoration:
                      const InputDecoration(
                    labelText: "Password",
                  ),
                ),
              ],
            ),
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () async {

                final result =
                    await AuthService.login(
                    usernameController.text,
                    passwordController.text,
                    role,
                );

                if (result["success"]) {

                  SessionManager.login(
                    username: result["username"],
                    role: result["role"],
                    userId: result["id"]
                  );

                  Navigator.pop(context);

                  if (result["role"] == "Admin") {
                    Navigator.pushNamed(
                      context,
                      "/admin",
                    );
                  }

                  else if (result["role"] == "Doctor") {
                    Navigator.pushNamed(
                      context,
                      "/doctor",
                    );
                  }

                  else if (result["role"] == "Patient") {
                    Navigator.pushNamed(
                      context,
                      "/patient",
                    );
                  }

                  else if (result["role"] ==
                      "Receptionist") {
                    Navigator.pushNamed(
                      context,
                      "/reception",
                    );
                  }

                  else if (result["role"] ==
                      "Pharmacist") {
                    Navigator.pushNamed(
                      context,
                      "/pharmacy",
                    );
                  }

                } else {

                  ScaffoldMessenger.of(context)
                      .showSnackBar(
                    SnackBar(
                      content: Text(
                        result["message"],
                      ),
                    ),
                  );
                }
              },
              child: const Text(
                "Login",
              ),
            ),
          ],
        );
      },
    );
  }
}