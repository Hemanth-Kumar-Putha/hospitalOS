import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/user_service.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  late Future<List<User>> users;

  @override
  void initState() {
    super.initState();

    users = UserService.getUsers();
  }

  void _showAddUserDialog() {
    final fullNameController = TextEditingController();
    final usernameController = TextEditingController();
    final passwordController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();

    String selectedRole = "Patient";

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Create User"),

              content: SizedBox(
                width: 450,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      TextField(
                        controller: fullNameController,
                        decoration: const InputDecoration(
                          labelText: "Full Name",
                        ),
                      ),

                      const SizedBox(height: 10),

                      TextField(
                        controller: usernameController,
                        decoration: const InputDecoration(
                          labelText: "Username",
                        ),
                      ),

                      const SizedBox(height: 10),

                      TextField(
                        controller: passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: "Password",
                        ),
                      ),

                      const SizedBox(height: 10),

                      DropdownButtonFormField<String>(
                        value: selectedRole,
                        decoration: const InputDecoration(
                          labelText: "Role",
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: "Patient",
                            child: Text("Patient"),
                          ),
                          DropdownMenuItem(
                            value: "Doctor",
                            child: Text("Doctor"),
                          ),
                          DropdownMenuItem(
                            value: "Nurse",
                            child: Text("Nurse"),
                          ),
                          DropdownMenuItem(
                            value: "Receptionist",
                            child: Text("Receptionist"),
                          ),
                          DropdownMenuItem(
                            value: "Pharmacist",
                            child: Text("Pharmacist"),
                          ),
                          DropdownMenuItem(
                            value: "Admin",
                            child: Text("Admin"),
                          ),
                        ],
                        onChanged: (value) {
                          setDialogState(() {
                            selectedRole = value!;
                          });
                        },
                      ),

                      const SizedBox(height: 10),

                      TextField(
                        controller: phoneController,
                        decoration: const InputDecoration(
                          labelText: "Phone Number",
                        ),
                      ),

                      const SizedBox(height: 10),

                      TextField(
                        controller: emailController,
                        decoration: const InputDecoration(
                          labelText: "Email",
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              actions: [

                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text("Cancel"),
                ),

                ElevatedButton(
                  onPressed: () async {

                    await UserService.createUser(
                      fullName: fullNameController.text,
                      username: usernameController.text,
                      password: passwordController.text,
                      role: selectedRole,
                      phoneNumber: phoneController.text,
                      email: emailController.text,
                    );

                    if (!mounted) return;

                    Navigator.pop(context);

                    setState(() {
                      users = UserService.getUsers();
                    });
                  },
                  child: const Text("Create"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Users"),
        actions: [
          ElevatedButton.icon(
            onPressed: () {
              _showAddUserDialog();
            },
            icon: const Icon(Icons.add),
            label: const Text("Add User"),
          ),
          const SizedBox(width: 20),
        ],
      ),
      body: FutureBuilder<List<User>>(
        future: users,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final data = snapshot.data!;

          return DataTable(
            columns: const [
              DataColumn(
                label: Text("ID"),
              ),
              DataColumn(
                label: Text("Name"),
              ),
              DataColumn(
                label: Text("Username"),
              ),
              DataColumn(
                label: Text("Role"),
              ),
              DataColumn(
                label: Text("Phone"),
              ),
              DataColumn(
                label: Text("Email"),
              ),
            ],
            rows: data.map((user) {
              return DataRow(
                cells: [
                  DataCell(
                    Text(
                      user.id.toString(),
                    ),
                  ),
                  DataCell(
                    Text(
                      user.fullName,
                    ),
                  ),
                  DataCell(
                    Text(
                      user.username,
                    ),
                  ),
                  DataCell(
                    Text(
                      user.role,
                    ),
                  ),
                  DataCell(
                    Text(
                      user.phoneNumber ?? "",
                    ),
                  ),
                  DataCell(
                    Text(
                      user.email ?? "",
                    ),
                  ),
                ],
              );
            }).toList(),
          );
        },
      ),
    );
  }
}