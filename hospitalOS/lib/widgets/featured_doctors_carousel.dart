import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';

import '../constants/departments.dart';
import '../models/doctor.dart';
import '../pages/doctor_public_profile_page.dart';
import '../services/session_manager.dart';
import '../services/user_service.dart';
import '../themes/app_theme.dart';

class FeaturedDoctorsCarousel extends StatefulWidget {
  const FeaturedDoctorsCarousel({super.key});

  @override
  State<FeaturedDoctorsCarousel> createState() =>
      _FeaturedDoctorsCarouselState();
}

class _FeaturedDoctorsCarouselState extends State<FeaturedDoctorsCarousel> {
  late Future<List<Doctor>> _featuredFuture;
  final PageController _pageController = PageController(viewportFraction: 1.0);
  Timer? _autoSlideTimer;
  int _currentIndex = 0;
  int _doctorCount = 0;

  @override
  void initState() {
    super.initState();
    _featuredFuture = UserService.getFeaturedDoctors();
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || _doctorCount <= 1 || !_pageController.hasClients) return;
      final next = (_currentIndex + 1) % _doctorCount;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    if (_doctorCount <= 1 || !_pageController.hasClients) return;
    final target = (index + _doctorCount) % _doctorCount;
    _pageController.animateToPage(
      target,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final heroHeight =
        (MediaQuery.sizeOf(context).height * 0.72).clamp(540.0, 680.0);

    return FutureBuilder<List<Doctor>>(
      future: _featuredFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SizedBox(
            height: heroHeight,
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        final doctors = snapshot.data ?? [];
        _doctorCount = doctors.length;

        if (doctors.isEmpty) {
          return const SizedBox.shrink();
        }

        return SizedBox(
          height: heroHeight,
          width: double.infinity,
          child: Stack(
            alignment: Alignment.center,
            children: [
              ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(
                  dragDevices: {
                    PointerDeviceKind.touch,
                    PointerDeviceKind.mouse,
                    PointerDeviceKind.trackpad,
                  },
                ),
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: doctors.length,
                  onPageChanged: (idx) {
                    setState(() => _currentIndex = idx);
                  },
                  itemBuilder: (context, index) {
                    final doctor = doctors[index];
                    final hasPhoto = doctor.profilePhoto != null &&
                        doctor.profilePhoto!.trim().isNotEmpty;
                    final isOwn = SessionManager.loggedIn &&
                        SessionManager.userId == doctor.id;
                    final specs = HospitalDepartments.parseSpecializations(
                      doctor.specialization,
                    );

                    void openProfile() {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DoctorPublicProfilePage(
                            doctorId: doctor.id,
                            isOwnProfile: isOwn,
                          ),
                        ),
                      );
                    }

                    return GestureDetector(
                      onTap: openProfile,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          DepartmentBackgroundImage(
                            department: doctor.department,
                            darkenOpacity: 0.78,
                          ),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final isWide = constraints.maxWidth >= 760;

                              final detailsColumn = Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (doctor.department.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withValues(alpha: 0.22),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: AppColors.primary.withValues(alpha: 0.75),
                                        ),
                                      ),
                                      child: Text(
                                        doctor.department.toUpperCase(),
                                        style: const TextStyle(
                                          color: AppColors.primary,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1.2,
                                        ),
                                      ),
                                    ),
                                  const SizedBox(height: 16),
                                  Text(
                                    UserService.formatDoctorName(doctor.fullName),
                                    textAlign: TextAlign.left,
                                    style: TextStyle(
                                      fontSize: isWide ? 38 : 28,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                      height: 1.15,
                                    ),
                                  ),
                                  if (doctor.designation.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      doctor.designation,
                                      textAlign: TextAlign.left,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                  if (specs.isNotEmpty) ...[
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      alignment: WrapAlignment.start,
                                      children: specs.take(5).map((s) {
                                        return Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                          child: Text(
                                            s,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                  if (doctor.bio.trim().isNotEmpty) ...[
                                    const SizedBox(height: 18),
                                    ConstrainedBox(
                                      constraints: const BoxConstraints(maxWidth: 620),
                                      child: Text(
                                        doctor.bio.trim(),
                                        textAlign: TextAlign.left,
                                        maxLines: 5,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          height: 1.6,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 22),
                                  ElevatedButton.icon(
                                    onPressed: openProfile,
                                    icon: Icon(
                                      isOwn ? Icons.edit : Icons.person_search,
                                      size: 18,
                                    ),
                                    label: Text(
                                      isOwn ? 'Edit My Public Page' : 'View Profile',
                                    ),
                                  ),
                                ],
                              );

                              final photoWidget = hasPhoto
                                  ? SizedBox(
                                      height: isWide ? heroHeight * 0.78 : 200,
                                      width: isWide ? 340 : 220,
                                      child: Image.network(
                                        "${UserService.baseUrl}/${doctor.profilePhoto}",
                                        fit: BoxFit.cover,
                                        alignment: Alignment.topCenter,
                                      ),
                                    )
                                  : SizedBox(
                                      height: isWide ? heroHeight * 0.72 : 160,
                                      width: isWide ? 280 : 180,
                                      child: Icon(
                                        Icons.person,
                                        size: isWide ? 140 : 90,
                                        color: Colors.white24,
                                      ),
                                    );

                              if (isWide) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 72,
                                    vertical: 28,
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Expanded(flex: 3, child: detailsColumn),
                                      const SizedBox(width: 36),
                                      photoWidget,
                                    ],
                                  ),
                                );
                              }

                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                  vertical: 20,
                                ),
                                child: SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Center(child: photoWidget),
                                      const SizedBox(height: 16),
                                      detailsColumn,
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              if (doctors.length > 1) ...[
                Positioned(
                  left: 16,
                  child: IconButton.filledTonal(
                    tooltip: 'Previous Featured Doctor',
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () => _goToPage(_currentIndex - 1),
                  ),
                ),
                Positioned(
                  right: 16,
                  child: IconButton.filledTonal(
                    tooltip: 'Next Featured Doctor',
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => _goToPage(_currentIndex + 1),
                  ),
                ),
                Positioned(
                  bottom: 14,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(doctors.length, (i) {
                      final active = i == _currentIndex;
                      return GestureDetector(
                        onTap: () => _goToPage(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: active ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: active ? AppColors.primary : Colors.white38,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
