import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../constants/departments.dart';
import '../models/doctor_public.dart';
import '../models/schedule_models.dart';
import '../services/schedule_service.dart';
import '../services/session_manager.dart';
import '../services/user_service.dart';
import 'doctor_schedule_page.dart';

class DoctorPublicProfilePage extends StatefulWidget {

  final int doctorId;
  final bool isOwnProfile;

  const DoctorPublicProfilePage({
    super.key,
    required this.doctorId,
    required this.isOwnProfile,
  });

  @override
  State<DoctorPublicProfilePage> createState() =>
      _DoctorPublicProfilePageState();
}

class _DoctorPublicProfilePageState
    extends State<DoctorPublicProfilePage> {

  late Future<DoctorPublic> _doctorFuture;
  late Future<List<ScheduleBlock>> _publicScheduleFuture;

  bool _showCalendar = false;
  DateTime _focusedMonthLocal =
      DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime? _selectedDateLocal;

  bool get _isOwnProfile =>
      widget.isOwnProfile ||
      (SessionManager.loggedIn && SessionManager.userId == widget.doctorId);

  final ImagePicker _picker = ImagePicker();

  bool _uploadingProfile = false;
  bool _uploadingBanner = false;
  int _cacheBuster = 0;

  bool _controllersLoaded = false;

  late TextEditingController bioController;
  late TextEditingController educationController;
  late TextEditingController feeController;

  Map<String, bool> fieldEditing = {};
  Map<String, String> savedValues = {};

  @override
  void initState() {
    super.initState();
    _doctorFuture =
        UserService.getDoctor(widget.doctorId);
    _publicScheduleFuture =
        ScheduleService.getDoctorPublicSchedule(widget.doctorId);
  }

  void _refreshPublicSchedule() {
    setState(() {
      _publicScheduleFuture =
          ScheduleService.getDoctorPublicSchedule(widget.doctorId);
    });
  }

  void _loadControllers(DoctorPublic doctor) {
    bioController =
        TextEditingController(text: doctor.bio);
    educationController =
        TextEditingController(text: doctor.education);
    feeController = TextEditingController(
      text: doctor.consultationFee.toStringAsFixed(0),
    );

    savedValues = {
      "bio": doctor.bio,
      "education": doctor.education,
      "consultation_fee":
          doctor.consultationFee.toStringAsFixed(0),
    };
  }

  Future<void> _saveTextField(
    String fieldKey,
    String backendKey,
    TextEditingController controller,
    String label, {
    bool isNumeric = false,
  }) async {

    dynamic value = controller.text;

    if (isNumeric) {
      value = double.tryParse(controller.text) ?? 0;
    }

    try {
      await UserService.updateProfile(
        widget.doctorId,
        {backendKey: value},
      );

      setState(() {
        savedValues[fieldKey] = controller.text;
        fieldEditing[fieldKey] = false;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("$label updated")),
      );
    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to update $label")),
      );
    }
  }

  void _cancelTextField(
    String fieldKey,
    TextEditingController controller,
  ) {
    setState(() {
      controller.text = savedValues[fieldKey] ?? "";
      fieldEditing[fieldKey] = false;
    });
  }

  Future<void> _pickAndUploadProfilePhoto() async {

    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (picked == null) return;

    setState(() => _uploadingProfile = true);

    try {
      await UserService.uploadDoctorProfilePhoto(
        widget.doctorId,
        picked,
      );

      setState(() {
        _doctorFuture =
            UserService.getDoctor(widget.doctorId);
        _cacheBuster++;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Profile photo updated"),
        ),
      );
    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to upload photo: $e")),
      );
    } finally {
      if (mounted) {
        setState(() => _uploadingProfile = false);
      }
    }
  }

  Future<void> _pickAndUploadBannerPhoto() async {

    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (picked == null) return;

    setState(() => _uploadingBanner = true);

    try {
      await UserService.uploadDoctorBannerPhoto(
        widget.doctorId,
        picked,
      );

      setState(() {
        _doctorFuture =
            UserService.getDoctor(widget.doctorId);
        _cacheBuster++;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Banner photo updated")),
      );
    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to upload banner: $e")),
      );
    } finally {
      if (mounted) {
        setState(() => _uploadingBanner = false);
      }
    }
  }

  Widget _cardHeader(String title, String fieldKey) {
    final bool editingThis = fieldEditing[fieldKey] ?? false;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (widget.isOwnProfile)
          editingThis
              ? const SizedBox.shrink()
              : IconButton(
                  icon: const Icon(Icons.edit, size: 18),
                  onPressed: () => setState(
                    () => fieldEditing[fieldKey] = true,
                  ),
                ),
      ],
    );
  }

  Widget _saveCancelRow(
    String fieldKey,
    String backendKey,
    TextEditingController controller,
    String label, {
    bool isNumeric = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton.icon(
          onPressed: () => _saveTextField(
            fieldKey,
            backendKey,
            controller,
            label,
            isNumeric: isNumeric,
          ),
          icon: const Icon(Icons.check,
              color: Colors.greenAccent, size: 18),
          label: const Text("Save"),
        ),
        TextButton.icon(
          onPressed: () =>
              _cancelTextField(fieldKey, controller),
          icon: const Icon(Icons.close,
              color: Colors.redAccent, size: 18),
          label: const Text("Cancel"),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: FutureBuilder<DoctorPublic>(

        future: _doctorFuture,

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final doctor = snapshot.data!;

          if (!_controllersLoaded) {
            _loadControllers(doctor);
            _controllersLoaded = true;
          }

          final bannerUrl = doctor.bannerPhoto != null
              ? "${UserService.baseUrl}/${doctor.bannerPhoto}?v=$_cacheBuster"
              : null;

          final profileUrl = doctor.profilePhoto != null
              ? "${UserService.baseUrl}/${doctor.profilePhoto}?v=$_cacheBuster"
              : null;

          final bioEditing = fieldEditing["bio"] ?? false;
          final eduEditing = fieldEditing["education"] ?? false;
          final feeEditing =
              fieldEditing["consultation_fee"] ?? false;

          return SingleChildScrollView(

            child: Column(
              children: [

                Stack(
                  children: [
                    bannerUrl != null
                        ? Image.network(
                            bannerUrl,
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            height: 200,
                            width: double.infinity,
                            color: Colors.blueGrey,
                          ),

                    if (widget.isOwnProfile)
                      Positioned(
                        right: 12,
                        bottom: 12,
                        child: _uploadingBanner
                            ? const CircleAvatar(
                                radius: 18,
                                backgroundColor: Colors.black54,
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            : CircleAvatar(
                                radius: 18,
                                backgroundColor: Colors.black54,
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.camera_alt,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  onPressed:
                                      _pickAndUploadBannerPhoto,
                                ),
                              ),
                      ),
                  ],
                ),

                Transform.translate(
                  offset: const Offset(0, -60),
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundImage: profileUrl != null
                            ? NetworkImage(profileUrl)
                            : null,
                        child: profileUrl == null
                            ? const Icon(Icons.person, size: 60)
                            : null,
                      ),
                      if (widget.isOwnProfile)
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: _uploadingProfile
                              ? const CircleAvatar(
                                  radius: 16,
                                  backgroundColor: Colors.black54,
                                  child: SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  ),
                                )
                              : CircleAvatar(
                                  radius: 16,
                                  backgroundColor: Colors.black54,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(
                                      Icons.camera_alt,
                                      color: Colors.white,
                                      size: 14,
                                    ),
                                    onPressed:
                                        _pickAndUploadProfilePhoto,
                                  ),
                                ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  UserService.formatDoctorName(doctor.fullName),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                // locked — admin-controlled credentials
                Text(
                  doctor.department,
                  style: const TextStyle(fontSize: 16, color: Colors.white70),
                ),
                const SizedBox(height: 8),
                if (HospitalDepartments.parseSpecializations(doctor.specialization).isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: HospitalDepartments.parseSpecializations(doctor.specialization)
                          .map((s) => Chip(label: Text(s)))
                          .toList(),
                    ),
                  ),

                const SizedBox(height: 20),

                // ── About (editable) ──
                Card(
                  margin: const EdgeInsets.all(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        _cardHeader("About", "bio"),
                        const SizedBox(height: 10),
                        bioEditing
                            ? TextField(
                                controller: bioController,
                                autofocus: true,
                                maxLines: 4,
                                decoration:
                                    const InputDecoration(
                                  border: OutlineInputBorder(),
                                  hintText:
                                      "Write a short bio...",
                                ),
                              )
                            : Text(
                                bioController.text.isEmpty
                                    ? "-"
                                    : bioController.text,
                              ),
                        if (bioEditing) ...[
                          const SizedBox(height: 8),
                          _saveCancelRow(
                            "bio",
                            "bio",
                            bioController,
                            "Bio",
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // ── Education (editable) ──
                Card(
                  margin: const EdgeInsets.all(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        _cardHeader("Education", "education"),
                        const SizedBox(height: 10),
                        eduEditing
                            ? TextField(
                                controller: educationController,
                                autofocus: true,
                                maxLines: 3,
                                decoration:
                                    const InputDecoration(
                                  border: OutlineInputBorder(),
                                  hintText:
                                      "e.g. MBBS, MS Orthopedics",
                                ),
                              )
                            : Text(
                                educationController.text.isEmpty
                                    ? "-"
                                    : educationController.text,
                              ),
                        if (eduEditing) ...[
                          const SizedBox(height: 8),
                          _saveCancelRow(
                            "education",
                            "education",
                            educationController,
                            "Education",
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // ── Professional Details ──
                // experience is locked, consultation fee is editable
                Card(
                  margin: const EdgeInsets.all(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Professional Details",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Experience: ${doctor.experienceYears} Years",
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Text("Consultation Fee: ₹"),
                            Expanded(
                              child: feeEditing
                                  ? TextField(
                                      controller: feeController,
                                      autofocus: true,
                                      keyboardType:
                                          const TextInputType
                                              .numberWithOptions(
                                        decimal: true,
                                      ),
                                      decoration:
                                          const InputDecoration(
                                        isDense: true,
                                        border:
                                            OutlineInputBorder(),
                                      ),
                                    )
                                  : Text(feeController.text),
                            ),
                            if (widget.isOwnProfile)
                              feeEditing
                                  ? Row(
                                      mainAxisSize:
                                          MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.check,
                                            color:
                                                Colors.greenAccent,
                                            size: 20,
                                          ),
                                          onPressed: () =>
                                              _saveTextField(
                                            "consultation_fee",
                                            "consultation_fee",
                                            feeController,
                                            "Consultation fee",
                                            isNumeric: true,
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.close,
                                            color:
                                                Colors.redAccent,
                                            size: 20,
                                          ),
                                          onPressed: () =>
                                              _cancelTextField(
                                            "consultation_fee",
                                            feeController,
                                          ),
                                        ),
                                      ],
                                    )
                                  : IconButton(
                                      icon: const Icon(
                                        Icons.edit,
                                        size: 18,
                                      ),
                                      onPressed: () => setState(
                                        () => fieldEditing[
                                            "consultation_fee"] = true,
                                      ),
                                    ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Consultation Timings (Today / Next Available + Small Calendar) ──
                Card(
                  margin: const EdgeInsets.all(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Consultation Timings",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  "Public Time (${DateTime.now().timeZoneName})",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                            OutlinedButton.icon(
                              icon: Icon(
                                _showCalendar
                                    ? Icons.calendar_today
                                    : Icons.calendar_month,
                                size: 18,
                              ),
                              label: Text(
                                _showCalendar ? "Hide Calendar" : "View Calendar",
                              ),
                              onPressed: () {
                                setState(() => _showCalendar = !_showCalendar);
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        FutureBuilder<List<ScheduleBlock>>(
                          future: _publicScheduleFuture,
                          builder: (context, schedSnap) {
                            if (schedSnap.connectionState ==
                                ConnectionState.waiting) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            if (schedSnap.hasError) {
                              return const Text(
                                "Could not load consultation timings.",
                                style: TextStyle(color: Colors.redAccent),
                              );
                            }

                            final now = DateTime.now();
                            final todayLocal = DateTime(now.year, now.month, now.day);
                            final blocks = (schedSnap.data ?? [])
                                .where((b) => b.endUtc.toLocal().isAfter(now))
                                .toList();

                            // Group blocks by local date key YYYY-MM-DD
                            final Map<String, List<ScheduleBlock>> byDate = {};
                            for (final b in blocks) {
                              final key = ScheduleService.formatLocalDate(b.startUtc);
                              byDate.putIfAbsent(key, () => []).add(b);
                            }

                            final todayKey = ScheduleService.formatLocalDate(todayLocal);
                            final sortedKeys = byDate.keys.toList()..sort();

                            // Determine which date to show:
                            // 1) User-picked calendar date if set
                            // 2) Today if available today
                            // 3) Next available upcoming day
                            DateTime displayDateLocal;
                            String headerLabel;

                            if (_selectedDateLocal != null) {
                              displayDateLocal = _selectedDateLocal!;
                              final selKey = ScheduleService.formatLocalDate(displayDateLocal);
                              headerLabel = selKey == todayKey
                                  ? "Today's Free Consultation Timings ($selKey)"
                                  : "Available Timings for $selKey";
                            } else if (byDate.containsKey(todayKey)) {
                              displayDateLocal = todayLocal;
                              headerLabel = "Today's Free Consultation Timings ($todayKey)";
                            } else if (sortedKeys.isNotEmpty) {
                              final nextKey = sortedKeys.first;
                              final parts = nextKey.split('-').map(int.parse).toList();
                              displayDateLocal = DateTime(parts[0], parts[1], parts[2]);
                              headerLabel = "Next Available Day ($nextKey)";
                            } else {
                              displayDateLocal = todayLocal;
                              headerLabel = "No Upcoming Consultation Timings";
                            }

                            final displayKey = ScheduleService.formatLocalDate(displayDateLocal);
                            final dayBlocks = byDate[displayKey] ?? [];

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (_showCalendar) ...[
                                  _buildCompactLocalCalendar(
                                    activeDateKeys: byDate.keys.toSet(),
                                    selectedDateLocal: displayDateLocal,
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        headerLabel,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.greenAccent,
                                        ),
                                      ),
                                    ),
                                    if (_selectedDateLocal != null)
                                      TextButton(
                                        onPressed: () {
                                          setState(() => _selectedDateLocal = null);
                                        },
                                        child: const Text("Back to Next Available"),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                if (dayBlocks.isEmpty)
                                  Text(
                                    blocks.isEmpty
                                        ? "No upcoming consultation timings published yet."
                                        : "No consultation timings listed for $displayKey.",
                                    style: const TextStyle(color: Colors.white70),
                                  )
                                else
                                  ...dayBlocks.map((b) {
                                    final startLocal =
                                        ScheduleService.formatLocalHm(b.startUtc);
                                    final endLocal =
                                        ScheduleService.formatLocalHm(b.endUtc);
                                    return Container(
                                      width: double.infinity,
                                      margin: const EdgeInsets.only(bottom: 8),
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: Colors.green.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: Colors.green.withValues(alpha: 0.45),
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "$startLocal - $endLocal  •  ${b.title}",
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                          if (b.notes.isNotEmpty) ...[
                                            const SizedBox(height: 4),
                                            Text(
                                              "Note: ${b.notes}",
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontStyle: FontStyle.italic,
                                                color: Colors.white70,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    );
                                  }),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                if (_isOwnProfile) ...[
                  ElevatedButton.icon(
                    icon: const Icon(Icons.calendar_month),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DoctorSchedulePage(
                            doctorId: widget.doctorId,
                            doctorName: doctor.fullName,
                          ),
                        ),
                      );
                      _refreshPublicSchedule();
                    },
                    label: const Text("Manage Schedule"),
                  ),
                ] else
                  ElevatedButton(
                    onPressed: () {
                      // Book Appointment
                    },
                    child: const Text("Book Appointment"),
                  ),

                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCompactLocalCalendar({
    required Set<String> activeDateKeys,
    required DateTime selectedDateLocal,
  }) {
    const monthNames = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    const weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    final firstOfMonth =
        DateTime(_focusedMonthLocal.year, _focusedMonthLocal.month, 1);
    final daysInMonth =
        DateTime(_focusedMonthLocal.year, _focusedMonthLocal.month + 1, 0).day;
    final leadingEmpty = firstOfMonth.weekday - 1;
    final rows = ((leadingEmpty + daysInMonth) / 7).ceil();
    final now = DateTime.now();
    final todayKey = ScheduleService.formatLocalDate(
      DateTime(now.year, now.month, now.day),
    );
    final selectedKey = ScheduleService.formatLocalDate(selectedDateLocal);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, size: 20),
                onPressed: () {
                  setState(() {
                    _focusedMonthLocal = DateTime(
                      _focusedMonthLocal.year,
                      _focusedMonthLocal.month - 1,
                      1,
                    );
                  });
                },
              ),
              Text(
                '${monthNames[_focusedMonthLocal.month - 1]} ${_focusedMonthLocal.year}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right, size: 20),
                onPressed: () {
                  setState(() {
                    _focusedMonthLocal = DateTime(
                      _focusedMonthLocal.year,
                      _focusedMonthLocal.month + 1,
                      1,
                    );
                  });
                },
              ),
            ],
          ),
          Row(
            children: weekDays
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: const TextStyle(fontSize: 11, color: Colors.white60),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 4),
          ...List.generate(rows, (r) {
            return Row(
              children: List.generate(7, (c) {
                final dayNum = r * 7 + c - leadingEmpty + 1;
                if (dayNum < 1 || dayNum > daysInMonth) {
                  return const Expanded(child: SizedBox(height: 32));
                }
                final cellDate = DateTime(
                  _focusedMonthLocal.year,
                  _focusedMonthLocal.month,
                  dayNum,
                );
                final key = ScheduleService.formatLocalDate(cellDate);
                final isSelected = key == selectedKey;
                final isToday = key == todayKey;
                final hasSlots = activeDateKeys.contains(key);

                return Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () {
                      setState(() => _selectedDateLocal = cellDate);
                    },
                    child: Container(
                      height: 32,
                      margin: const EdgeInsets.all(1.5),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.blueAccent.withValues(alpha: 0.35)
                            : null,
                        borderRadius: BorderRadius.circular(6),
                        border: isSelected
                            ? Border.all(color: Colors.blueAccent)
                            : isToday
                                ? Border.all(color: Colors.amber)
                                : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$dayNum',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSelected || isToday
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          if (hasSlots)
                            Container(
                              width: 5,
                              height: 5,
                              decoration: const BoxDecoration(
                                color: Colors.greenAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            );
          }),
        ],
      ),
    );
  }
}