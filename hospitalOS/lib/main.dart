import 'package:flutter/material.dart';
import 'routes.dart';
import 'pages/digital_twin_page.dart';

void main() {
  runApp(const HospitalOS());
}

class HospitalOS extends StatelessWidget {
  const HospitalOS({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HospitalOS',

      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF222327),
      ),

      initialRoute: "/",
      routes: AppRoutes.routes,

    
    );
  }
}