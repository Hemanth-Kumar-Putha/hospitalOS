import 'package:flutter/material.dart';

class HospitalDepartments {
  static const List<String> all = [
    'Cardiology',
    'Orthopedics',
    'Neurology',
    'Pediatrics',
    'Dermatology',
    'Oncology',
    'Gastroenterology',
    'Gynecology',
    'Ophthalmology',
    'ENT',
    'General Medicine',
    'Emergency Medicine',
    'Radiology',
    'Psychiatry',
    'Urology',
    'Pulmonology',
  ];

  static String slug(String department) {
    return department
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }

  static List<String> assetCandidates(String department) {
    final s = slug(department);
    if (s.isEmpty) return const [];
    return [
      'assets/images/department/$s.png',
      'assets/images/department/$s.jpg',
      'assets/images/department/$s.jpeg',
      'assets/images/department/$s.webp',
    ];
  }

  static List<String> parseSpecializations(String? raw) {
    if (raw == null || raw.trim().isEmpty) return [];
    return raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();
  }

  static String joinSpecializations(List<String> specs) {
    return specs
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .join(', ');
  }
}

/// Renders the department photo from `assets/images/department/<slug>.(png|jpg|jpeg|webp)`
/// with a darkened luxury overlay and graceful gradient fallback if no image is added yet.
class DepartmentBackgroundImage extends StatelessWidget {
  final String department;
  final double darkenOpacity;

  const DepartmentBackgroundImage({
    super.key,
    required this.department,
    this.darkenOpacity = 0.62,
  });

  @override
  Widget build(BuildContext context) {
    final candidates = HospitalDepartments.assetCandidates(department);
    return Stack(
      fit: StackFit.expand,
      children: [
        _buildFallbackGradient(),
        if (candidates.isNotEmpty) _tryLoadAsset(candidates, 0),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: (darkenOpacity - 0.12).clamp(0.2, 0.9)),
                Colors.black.withValues(alpha: darkenOpacity.clamp(0.3, 0.92)),
                Colors.black.withValues(alpha: (darkenOpacity + 0.18).clamp(0.4, 0.96)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _tryLoadAsset(List<String> candidates, int index) {
    if (index >= candidates.length) {
      return const SizedBox.shrink();
    }
    return Image.asset(
      candidates[index],
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _tryLoadAsset(candidates, index + 1),
    );
  }

  Widget _buildFallbackGradient() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF141A24),
            Color(0xFF1E2634),
            Color(0xFF0E1219),
          ],
        ),
      ),
    );
  }
}
