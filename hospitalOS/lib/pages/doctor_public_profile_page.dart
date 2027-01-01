import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/doctor_public.dart';
import '../services/user_service.dart';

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
                  doctor.fullName,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                // locked — admin-controlled credentials
                Text(doctor.specialization),
                Text(doctor.department),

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

                // ── Availability (unchanged, still static) ──
                Card(
                  margin: const EdgeInsets.all(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: const [
                        Text(
                          "Availability",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text("Monday: 9 AM - 5 PM"),
                        Text("Tuesday: 9 AM - 5 PM"),
                        Text("Wednesday: Off"),
                        Text("Thursday: 9 AM - 5 PM"),
                        Text("Friday: 9 AM - 5 PM"),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                if (widget.isOwnProfile) ...[
                  ElevatedButton(
                    onPressed: () {
                      // Manage Schedule
                    },
                    child: const Text("Manage Schedule"),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: null,
                    child: const Text("Book Appointment"),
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
}