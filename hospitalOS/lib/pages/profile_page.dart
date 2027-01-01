import 'package:flutter/material.dart';
import '../services/session_manager.dart';
import '../models/user_profile.dart';
import '../services/user_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<UserProfile> profile;

  bool isEditingProfile = false;
  bool controllersLoaded = false;

  // tracks which individual field is currently in edit mode
  Map<String, bool> fieldEditing = {};

  // last saved value per field, used to revert on cancel
  Map<String, String> savedValues = {};

  late TextEditingController phoneController;
  late TextEditingController emailController;
  late TextEditingController addressController;
  late TextEditingController emergencyContactController;
  late TextEditingController bloodController;

  @override
  void initState() {
    super.initState();

    profile = UserService.getProfile(
      SessionManager.userId!,
    );
  }

  void loadControllers(UserProfile user) {
    phoneController = TextEditingController(
      text: user.phoneNumber ?? "",
    );

    emailController = TextEditingController(
      text: user.email ?? "",
    );

    addressController = TextEditingController(
      text: user.address ?? "",
    );

    emergencyContactController = TextEditingController(
      text: user.emergencyContact ?? "",
    );

    bloodController = TextEditingController(
      text: user.bloodGroup ?? "",
    );

    savedValues = {
      "phone": user.phoneNumber ?? "",
      "email": user.email ?? "",
      "address": user.address ?? "",
      "emergency_contact": user.emergencyContact ?? "",
      "blood_group": user.bloodGroup ?? "",
    };
  }

  Future<void> _saveField(
    int userId,
    String fieldKey,
    String backendKey,
    TextEditingController controller,
    String label,
  ) async {
    final newValue = controller.text;

    try {
      await UserService.updateProfile(
        userId,
        {backendKey: newValue},
      );

      setState(() {
        savedValues[fieldKey] = newValue;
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

  void _cancelField(
    String fieldKey,
    TextEditingController controller,
  ) {
    setState(() {
      controller.text = savedValues[fieldKey] ?? "";
      fieldEditing[fieldKey] = false;
    });
  }

  String getBackgroundImage(String role) {
    switch (role) {
      case "Doctor":
        return "assets/images/doctor_bg.jpg";

      case "Admin":
        return "assets/images/admin_bg.jpg";

      case "Receptionist":
        return "assets/images/reception_bg.jpg";

      case "Pharmacist":
        return "assets/images/pharmacy_bg.jpg";

      case "Patient":
        return "assets/images/patient_bg.jpg";

      default:
        return "assets/images/hospital1.jpg";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Profile"),
      ),

      body: FutureBuilder<UserProfile>(
        future: profile,

        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text(
                "Profile not found",
              ),
            );
          }

          final user = snapshot.data!;

          if (!controllersLoaded) {
            loadControllers(user);
            controllersLoaded = true;
          }

          return Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  getBackgroundImage(user.role),
                  fit: BoxFit.cover,
                ),
              ),

              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.black.withOpacity(0.85),
                        Colors.black.withOpacity(0.55),
                        Colors.black.withOpacity(0.85),
                      ],
                    ),
                  ),
                ),
              ),

              SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight:
                        MediaQuery.of(context).size.height,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 60,
                      vertical: 80,
                    ),

                    child: Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [
                        Expanded(
                          flex: 3,

                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,

                            children: [
                              Text(
                                user.fullName,
                                style: const TextStyle(
                                  fontSize: 42,
                                  fontWeight:
                                      FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),

                              const SizedBox(height: 10),

                              Text(
                                user.role,
                                style: const TextStyle(
                                  fontSize: 20,
                                  color:
                                      Colors.white70,
                                ),
                              ),

                              const SizedBox(height: 40),

                              const Divider(
                                color: Colors.white24,
                              ),

                              _sectionTitle("Professional Information"),

                              lockedRow(
                                "Employee ID",
                                user.employeeId ?? "",
                              ),

                              lockedRow(
                                "Department",
                                user.department ?? "",
                              ),

                              lockedRow(
                                "Designation",
                                user.designation ?? "",
                              ),

                              _profileRow(
                                "Specialization",
                                user.specialization ?? "",
                              ),

                              _profileRow(
                                "Primary Role",
                                user.primaryRole ?? "",
                              ),

                              _profileRow(
                                "Secondary Roles",
                                user.secondaryRoles ?? "",
                              ),

                              _sectionTitle("Contact Information"),

                              _editableFieldRow(
                                title: "Phone",
                                fieldKey: "phone",
                                backendKey: "phone_number",
                                controller: phoneController,
                                userId: user.id,
                              ),

                              _editableFieldRow(
                                title: "Email",
                                fieldKey: "email",
                                backendKey: "email",
                                controller: emailController,
                                userId: user.id,
                              ),

                              _editableFieldRow(
                                title: "Address",
                                fieldKey: "address",
                                backendKey: "address",
                                controller: addressController,
                                userId: user.id,
                              ),

                              _editableFieldRow(
                                title: "Emergency Contact",
                                fieldKey: "emergency_contact",
                                backendKey: "emergency_contact",
                                controller: emergencyContactController,
                                userId: user.id,
                              ),

                              _sectionTitle("Personal Information"),

                              _profileRow(
                                "Gender",
                                user.gender ?? "",
                              ),

                              _profileRow(
                                "Date Of Birth",
                                user.dateOfBirth ?? "",
                              ),

                              _editableFieldRow(
                                title: "Blood Group",
                                fieldKey: "blood_group",
                                backendKey: "blood_group",
                                controller: bloodController,
                                userId: user.id,
                              ),

                              _sectionTitle("Account Information"),

                              lockedRow(
                                "Username",
                                user.username,
                              ),

                              _profileRow(
                                "Joining Date",
                                user.joiningDate ?? "",
                              ),

                              _profileRow(
                                "Account Status",
                                user.accountStatus ?? "",
                              ),

                              _profileRow(
                                "Responsibilities",
                                user.responsibilities ?? "",
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 60),

                        Column(
                          children: [

                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white24,
                                  width: 3,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    blurRadius: 30,
                                    spreadRadius: 5,
                                    color: Colors.black54,
                                  ),
                                ],
                              ),
                              child: const CircleAvatar(
                                radius: 85,
                                backgroundColor: Color(0xff1C2541),
                                child: Icon(
                                  Icons.person,
                                  size: 90,
                                  color: Colors.white,
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xff1C2541),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 16,
                                ),
                              ),
                              onPressed: () {
                                setState(() {
                                  isEditingProfile = !isEditingProfile;

                                  // if closing edit mode, cancel any
                                  // field that's still mid-edit and
                                  // unsaved
                                  if (!isEditingProfile) {
                                    phoneController.text =
                                        savedValues["phone"] ?? "";
                                    emailController.text =
                                        savedValues["email"] ?? "";
                                    addressController.text =
                                        savedValues["address"] ?? "";
                                    emergencyContactController.text =
                                        savedValues["emergency_contact"] ??
                                            "";
                                    bloodController.text =
                                        savedValues["blood_group"] ?? "";

                                    fieldEditing.updateAll(
                                      (key, value) => false,
                                    );
                                  }
                                });
                              },
                              icon: Icon(
                                isEditingProfile
                                    ? Icons.check_circle
                                    : Icons.edit,
                              ),
                              label: Text(
                                isEditingProfile
                                    ? "Save Changes"
                                    : "Edit Profile",
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _profileRow(
    String title,
    String value,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 16,
      ),

      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.white12,
          ),
        ),
      ),

      child: Row(
        children: [

          SizedBox(
            width: 180,
            child: Text(
              title.toUpperCase(),
              style: const TextStyle(
                color: Colors.white54,
                letterSpacing: 1.5,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          Expanded(
            child: Text(
              value.isEmpty ? "-" : value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 32,
        bottom: 12,
      ),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  /// A row whose value only becomes an editable TextField, with its own
  /// save/cancel icons, once you tap the pencil icon next to it. The
  /// pencil icon itself only shows up while [isEditingProfile] is true.
  Widget _editableFieldRow({
    required String title,
    required String fieldKey,
    required String backendKey,
    required TextEditingController controller,
    required int userId,
  }) {
    final bool editingThis = fieldEditing[fieldKey] ?? false;

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 16,
      ),

      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.white12,
          ),
        ),
      ),

      child: Row(
        children: [

          SizedBox(
            width: 180,
            child: Text(
              title.toUpperCase(),
              style: const TextStyle(
                color: Colors.white54,
                letterSpacing: 1.5,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          Expanded(
            child: editingThis
                ? TextField(
                    controller: controller,
                    autofocus: true,
                    style: const TextStyle(
                      color: Colors.white,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                    ),
                  )
                : Text(
                    controller.text.isEmpty
                        ? "-"
                        : controller.text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
          ),

          if (isEditingProfile)
            SizedBox(
              width: editingThis ? 88 : 44,
              child: editingThis
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.check,
                            color: Colors.greenAccent,
                            size: 20,
                          ),
                          onPressed: () => _saveField(
                            userId,
                            fieldKey,
                            backendKey,
                            controller,
                            title,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close,
                            color: Colors.redAccent,
                            size: 20,
                          ),
                          onPressed: () =>
                              _cancelField(fieldKey, controller),
                        ),
                      ],
                    )
                  : IconButton(
                      icon: const Icon(
                        Icons.edit,
                        color: Colors.white70,
                        size: 18,
                      ),
                      onPressed: () => setState(
                        () => fieldEditing[fieldKey] = true,
                      ),
                    ),
            ),
        ],
      ),
    );
  }

  Widget lockedRow(
    String title,
    String value,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 16,
      ),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.white12,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [

          SizedBox(
            width: 180,
            child: Text(
              title.toUpperCase(),
              style: const TextStyle(
                color: Colors.white38,
                letterSpacing: 1.5,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  value.isEmpty ? "-" : value,
                  style: const TextStyle(
                    color: Colors.white38,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 4),

                const Text(
                  "Contact admin to change this detail",
                  style: TextStyle(
                    color: Colors.orange,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}