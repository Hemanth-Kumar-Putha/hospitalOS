import 'package:flutter/material.dart';
import '../models/user_profile.dart';

class EditProfilePage extends StatefulWidget {
  final UserProfile user;

  const EditProfilePage({
    super.key,
    required this.user,
  });

  @override
  State<EditProfilePage> createState() =>
      _EditProfilePageState();
}

class _EditProfilePageState
    extends State<EditProfilePage> {

  late TextEditingController phoneController;
  late TextEditingController emailController;
  late TextEditingController addressController;
  late TextEditingController emergencyController;

  @override
  void initState() {
    super.initState();

    phoneController = TextEditingController(
      text: widget.user.phoneNumber ?? "",
    );

    emailController = TextEditingController(
      text: widget.user.email ?? "",
    );

    addressController = TextEditingController(
      text: widget.user.address ?? "",
    );

    emergencyController = TextEditingController(
      text: widget.user.emergencyContact ?? "",
    );
  }

  @override
  void dispose() {
    phoneController.dispose();
    emailController.dispose();
    addressController.dispose();
    emergencyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Edit Profile",
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: ListView(
          children: [

            TextField(
              controller: phoneController,
              decoration: const InputDecoration(
                labelText: "Phone",
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: "Email",
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: addressController,
              decoration: const InputDecoration(
                labelText: "Address",
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: emergencyController,
              decoration: const InputDecoration(
                labelText: "Emergency Contact",
              ),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: () {
                // Save API call later
              },

              child: const Text(
                "Save Changes",
              ),
            ),
          ],
        ),
      ),
    );
  }
}