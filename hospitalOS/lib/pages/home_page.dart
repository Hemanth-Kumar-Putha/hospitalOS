import 'package:flutter/material.dart';
//import '../widgets/image_section.dart';
import '../widgets/fullscreen_section.dart';
import '../widgets/app_navbar.dart';
import '../widgets/featured_doctors_carousel.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [

            // NAVBAR
            const AppNavbar(),

            // HERO SECTION
            Container(
              height: MediaQuery.of(context).size.height,
              width: double.infinity,

              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(
                    "assets/images/hospital1.jpg",
                  ),
                  fit: BoxFit.cover,
                ),
              ),

              child: Container(
                padding: const EdgeInsets.only(left: 80),
                alignment: Alignment.centerLeft,

                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Colors.black87,
                      Colors.transparent,
                    ],
                  ),
                ),

                child: SizedBox(
                  width: 500,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      const Text(
                        "Advanced Healthcare For Everyone",
                        style: TextStyle(
                          fontSize: 54,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        "Modern facilities, expert doctors and patient-centered care.",
                        style: TextStyle(
                          fontSize: 20,
                        ),
                      ),

                      const SizedBox(height: 30),

                      ElevatedButton(
                        onPressed: () {},
                        child: const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text("Book Appointment"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // DEPARTMENTS SECTION
            const FullScreenSection(
              imagePath: "assets/images/departments.jpg",
              title: "Departments",
              subtitle:
                  "Cardiology, Neurology, Orthopedics, Pediatrics, Oncology and more.",
              buttonText: "Explore Departments",
              textLeft: false,
            ),

            // DOCTORS SECTION
            const Text(
              "Featured Doctors",
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 30),

            FeaturedDoctorsCarousel(),

            // FOOTER
            Container(
              height: 120,
              alignment: Alignment.center,
              child: const Text(
                "© HospitalOS",
              ),
            ),
          ],
        ),
      ),
    );
  }
}