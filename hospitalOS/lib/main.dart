import 'package:flutter/material.dart';
import 'routes.dart';
import 'themes/app_theme.dart';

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
      theme: AppTheme.darkTheme,
      initialRoute: "/",
      routes: AppRoutes.routes,
    );
  }
}