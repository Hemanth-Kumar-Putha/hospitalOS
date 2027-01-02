import 'package:flutter/material.dart';

import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'pages/admin_dashboard.dart';
import 'pages/digital_twin_page.dart';
import 'pages/users_page.dart';

import 'pages/doctor_dashboard.dart';
import 'pages/patient_dashboard.dart';
import 'pages/reception_dashboard.dart';
import 'pages/pharmacy_dashboard.dart';
import 'pages/profile_page.dart';
import 'pages/admin_appointment.dart';
import 'pages/doctor_page.dart';
import 'pages/contact_page.dart';

class AppRoutes {
  static const home = "/";
  static const login = "/login";
  static const admin = "/admin";

  static Map<String, WidgetBuilder> routes = {
    home: (context) => const HomePage(),
    login: (context) => const PortalSelectionPage(),
    admin: (context) => const AdminDashboard(),
    '/digital-twin': (context) =>
    const DigitalTwinPage(),
    '/users': (context) =>
    const UsersPage(),
    '/doctor': (context) =>
    const DoctorDashboard(),
    '/patient': (context) =>
    const PatientDashboard(),
    '/reception': (context) =>
    const ReceptionDashboard(),
    '/pharmacy': (context) =>
    const PharmacyDashboard(),
    '/profile': (context) =>
    const ProfilePage(),
      //"/appointments": (context) =>
          //const AppointmentPage(),

      //"/inventory": (context) =>
          //const InventoryPage(),
          '/admin-appointments': (context) =>
          const AdminAppointmentsPage(),
      '/doctors': (context) =>
      const DoctorsPage(),
      '/contact': (context) =>
      const ContactPage(),
    };
}