import 'package:flutter/material.dart';
import '../pages/digital_twin_page.dart';
import '../services/session_manager.dart';


class AppNavbar extends StatelessWidget {
  final bool loggedIn;

  const AppNavbar({
    super.key,
    this.loggedIn = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90,
      padding: const EdgeInsets.symmetric(horizontal: 50),

      decoration: const BoxDecoration(
        color: Color.fromARGB(255, 34, 39, 36),
      ),

      child: Row(
        children: [

          InkWell(
            onTap: () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                "/",
                (route) => false,
              );
            },
            child: const Text(
              "HospitalOS",
              style: TextStyle(
                color: Colors.white,
                fontSize: 42,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const Spacer(),

          TextButton(
            onPressed: () {

              if (!SessionManager.loggedIn) {

                Navigator.pushNamed(
                  context,
                  "/",
                );

                return;
              }

              switch (SessionManager.role) {

                case "Admin":
                  Navigator.pushNamed(
                    context,
                    "/admin",
                  );
                  break;

                case "Doctor":
                  Navigator.pushNamed(
                    context,
                    "/doctor",
                  );
                  break;

                case "Patient":
                  Navigator.pushNamed(
                    context,
                    "/patient",
                  );
                  break;

                case "Reception":
                  Navigator.pushNamed(
                    context,
                    "/reception",
                  );
                  break;

                case "Pharmacy":
                  Navigator.pushNamed(
                    context,
                    "/pharmacy-dashboard",
                  );
                  break;

                default:
                  Navigator.pushNamed(
                    context,
                    "/",
                  );
              }
            },
            child: const Text(
              "Home",
              style: TextStyle(
                color: Colors.white,
              ),
            ),
          ),

          _navButton(
            context,
            "Doctors",
            "/doctors",
          ),

          _navButton(
            context,
            "Departments",
            "/departments",
          ),

          _navButton(
            context,
            "Pharmacy",
            "/pharmacy",
          ),

          _navButton(
            context,
            "Digital Twin",
            "/digital-twin",
          ),

          _navButton(
            context,
            "Contact",
            "/contact",
          ),

          const SizedBox(width: 20),

          ElevatedButton(
            onPressed: () {},
            child: const Text("Book Appointment"),
          ),

          const SizedBox(width: 20),

          SessionManager.loggedIn
            ? PopupMenuButton(
                child: Row(
                  children: [

                    const CircleAvatar(
                      child: Icon(Icons.person),
                    ),

                    const SizedBox(width: 10),

                    Text(
                      SessionManager.username ??
                          "",
                    ),
                  ],
                ),

                itemBuilder: (context) => [

                  const PopupMenuItem(
                    value: "profile",
                    child: Text("Profile"),
                  ),

                  const PopupMenuItem(
                    value: "logout",
                    child: Text("Logout"),
                  ),
                ],

                onSelected: (value) {

                  if (value == "profile") {

                    Navigator.pushNamed(
                      context,
                      "/profile",
                    );
                  }

                  if (value == "logout") {

                    SessionManager.logout();

                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      "/",
                      (route) => false,
                    );
                  }
                },
              )
            : SessionManager.loggedIn
              ? PopupMenuButton<String>(
                  child: Row(
                    children: [

                      const CircleAvatar(
                        child: Icon(Icons.person),
                      ),

                      const SizedBox(width: 10),

                      Text(
                        SessionManager.username ?? "",
                      ),
                    ],
                  ),

                  itemBuilder: (context) => [

                    const PopupMenuItem(
                      value: "profile",
                      child: Text("Profile"),
                    ),

                    const PopupMenuItem(
                      value: "logout",
                      child: Text("Logout"),
                    ),
                  ],

                  onSelected: (value) {

                    if (value == "logout") {

                      SessionManager.logout();

                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        "/",
                        (route) => false,
                      );
                    }
                  },
                )
              : OutlinedButton(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      "/login",
                    );
                  },
                  child: const Text("Login"),
                ),
        ],
      ),
    );
  }

  Widget _navButton(
    BuildContext context,
    String text,
    String route,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: TextButton(
        onPressed: () {
          Navigator.pushNamed(
            context,
            route,
          );
        },
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}