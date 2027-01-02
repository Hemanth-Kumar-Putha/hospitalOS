import 'package:flutter/material.dart';

import '../constants/departments.dart';
import '../models/doctor.dart';
import '../services/session_manager.dart';
import '../services/user_service.dart';
import '../widgets/featured_doctors_carousel.dart';
import 'doctor_public_profile_page.dart';

class DoctorsPage extends StatefulWidget {
  const DoctorsPage({super.key});

  @override
  State<DoctorsPage> createState() => _DoctorsPageState();
}

class _DoctorsPageState extends State<DoctorsPage> {
  late Future<List<Doctor>> _doctorsFuture;
  String _searchQuery = '';
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    _doctorsFuture = UserService.getDoctors();
  }

  void _reloadDoctors() {
    setState(() {
      _doctorsFuture = UserService.getDoctors();
    });
  }

  List<String> _buildFilters(List<Doctor> doctors) {
    final set = <String>{'All'};
    for (final d in doctors) {
      if (d.department.trim().isNotEmpty) {
        set.add(d.department.trim());
      }
      for (final spec in HospitalDepartments.parseSpecializations(d.specialization)) {
        set.add(spec);
      }
    }
    if (set.length == 1) {
      set.addAll(['Cardiology', 'Orthopedics', 'Neurology']);
    }
    return set.toList();
  }

  List<Doctor> _filterDoctors(List<Doctor> doctors) {
    final q = _searchQuery.trim().toLowerCase();
    return doctors.where((d) {
      final specs = HospitalDepartments.parseSpecializations(d.specialization);
      final matchesFilter = _selectedFilter == 'All' ||
          d.department.trim().toLowerCase() == _selectedFilter.toLowerCase() ||
          specs.any((s) => s.toLowerCase() == _selectedFilter.toLowerCase());

      if (!matchesFilter) return false;
      if (q.isEmpty) return true;

      return d.fullName.toLowerCase().contains(q) ||
          d.specialization.toLowerCase().contains(q) ||
          d.department.toLowerCase().contains(q) ||
          d.designation.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Doctors"),
        actions: [
          IconButton(
            tooltip: "Refresh",
            icon: const Icon(Icons.refresh),
            onPressed: _reloadDoctors,
          ),
        ],
      ),
      body: FutureBuilder<List<Doctor>>(
        future: _doctorsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text("Failed to load doctors: ${snapshot.error}"),
            );
          }

          final allDoctors = snapshot.data ?? [];
          final filters = _buildFilters(allDoctors);
          if (!filters.contains(_selectedFilter)) {
            _selectedFilter = 'All';
          }
          final filteredDoctors = _filterDoctors(allDoctors);

          return ListView(
            children: [
              const FeaturedDoctorsCarousel(),

              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: "Search Doctors by name, department, specialization...",
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(() => _searchQuery = ''),
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
              ),

              SizedBox(
                height: 50,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  scrollDirection: Axis.horizontal,
                  itemCount: filters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final label = filters[index];
                    final selected = _selectedFilter == label;
                    return ChoiceChip(
                      label: Text(label),
                      selected: selected,
                      onSelected: (_) {
                        setState(() => _selectedFilter = label);
                      },
                    );
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  "All Doctors (${filteredDoctors.length})",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              if (filteredDoctors.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text("No doctors match your search or filter."),
                  ),
                )
              else
                ...filteredDoctors.map((doctor) {
                  final isOwn = SessionManager.loggedIn &&
                      SessionManager.userId == doctor.id;
                  final hasPhoto = doctor.profilePhoto != null &&
                      doctor.profilePhoto!.trim().isNotEmpty;

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        radius: 28,
                        backgroundImage: hasPhoto
                            ? NetworkImage(
                                "${UserService.baseUrl}/${doctor.profilePhoto}",
                              )
                            : null,
                        child: !hasPhoto
                            ? const Icon(Icons.person)
                            : null,
                      ),
                      title: Text(
                        UserService.formatDoctorName(doctor.fullName),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (doctor.specialization.isNotEmpty)
                            Text(doctor.specialization),
                          if (doctor.department.isNotEmpty)
                            Text(doctor.department),
                        ],
                      ),
                      trailing: isOwn
                          ? Chip(
                              avatar: const Icon(Icons.edit, size: 16),
                              label: const Text("Edit Public Page"),
                              backgroundColor: Colors.blue.withValues(alpha: 0.2),
                            )
                          : const Icon(Icons.arrow_forward_ios),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DoctorPublicProfilePage(
                              doctorId: doctor.id,
                              isOwnProfile: isOwn,
                            ),
                          ),
                        );
                        _reloadDoctors();
                      },
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}
