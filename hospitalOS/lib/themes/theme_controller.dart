import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'hospital_theme.dart';

class ThemeController extends ChangeNotifier {

  HospitalTheme currentTheme =
      ThemePresets.luxuryMedical;

  void changeTheme(HospitalTheme theme) {
    currentTheme = theme;
    notifyListeners();
  }
}