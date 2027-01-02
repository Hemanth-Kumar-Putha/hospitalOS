import 'package:flutter/material.dart';

import '../constants/departments.dart';
import '../models/user.dart';
import '../services/user_service.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  late Future<List<User>> users;
  String _searchQuery = '';
  String _roleFilter = 'All';

  static const _roles = [
    'Patient',
    'Doctor',
    'Nurse',
    'Receptionist',
    'Pharmacist',
    'Admin',
  ];

  @override
  void initState() {
    super.initState();
    users = UserService.getUsers();
  }

  void _reloadUsers() {
    setState(() {
      users = UserService.getUsers();
    });
  }

  Future<void> _showUserFormDialog({Map<String, dynamic>? existingUser}) async {
    final isEdit = existingUser != null;

    final fullNameCtrl = TextEditingController(text: existingUser?['full_name']?.toString() ?? '');
    final usernameCtrl = TextEditingController(text: existingUser?['username']?.toString() ?? '');
    final passwordCtrl = TextEditingController();
    final phoneCtrl = TextEditingController(text: existingUser?['phone_number']?.toString() ?? '');
    final emailCtrl = TextEditingController(text: existingUser?['email']?.toString() ?? '');
    final employeeIdCtrl = TextEditingController(text: existingUser?['employee_id']?.toString() ?? '');
    final addressCtrl = TextEditingController(text: existingUser?['address']?.toString() ?? '');
    final emergencyCtrl = TextEditingController(text: existingUser?['emergency_contact']?.toString() ?? '');
    final bloodCtrl = TextEditingController(text: existingUser?['blood_group']?.toString() ?? '');
    final genderCtrl = TextEditingController(text: existingUser?['gender']?.toString() ?? '');
    final heightCtrl = TextEditingController(text: existingUser?['height_cm']?.toString() ?? '');
    final weightCtrl = TextEditingController(text: existingUser?['weight_kg']?.toString() ?? '');

    // Doctor-specific controllers
    final existingDept = existingUser?['department']?.toString().trim() ?? '';
    String selectedDepartment = existingDept.isNotEmpty
        ? existingDept
        : HospitalDepartments.all.first;
    final deptOptions = <String>{
      ...HospitalDepartments.all,
      if (existingDept.isNotEmpty) existingDept,
    }.toList();

    final List<String> specializations = HospitalDepartments.parseSpecializations(
      existingUser?['specialization']?.toString(),
    );
    final specInputCtrl = TextEditingController();
    final desigCtrl = TextEditingController(text: existingUser?['designation']?.toString() ?? '');
    final expCtrl = TextEditingController(text: existingUser?['experience_years']?.toString() ?? '');
    final feeCtrl = TextEditingController(text: existingUser?['consultation_fee']?.toString() ?? '');
    final eduCtrl = TextEditingController(text: existingUser?['education']?.toString() ?? '');
    final bioCtrl = TextEditingController(text: existingUser?['bio']?.toString() ?? '');
    bool isFeatured = existingUser?['is_featured'] == true;

    String selectedRole = existingUser?['role']?.toString() ?? 'Patient';
    if (!_roles.contains(selectedRole)) {
      selectedRole = 'Patient';
    }
    String accountStatus = existingUser?['account_status']?.toString() ?? 'Active';
    if (accountStatus.isEmpty) accountStatus = 'Active';

    String? errorMsg;

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final isDoctor = selectedRole == 'Doctor';
            return AlertDialog(
              title: Text(isEdit ? 'Edit User (#${existingUser['id']})' : 'Create New User'),
              content: SizedBox(
                width: 540,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (errorMsg != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.redAccent),
                          ),
                          child: Text(errorMsg!, style: const TextStyle(color: Colors.redAccent)),
                        ),
                        const SizedBox(height: 12),
                      ],
                      const Text('Account & Basic Info', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: fullNameCtrl,
                              decoration: const InputDecoration(labelText: 'Full Name *'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: usernameCtrl,
                              decoration: const InputDecoration(labelText: 'Username *'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: passwordCtrl,
                              obscureText: true,
                              decoration: InputDecoration(
                                labelText: isEdit ? 'New Password (optional)' : 'Password *',
                                hintText: isEdit ? 'Leave blank to keep' : null,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: selectedRole,
                              decoration: const InputDecoration(labelText: 'Role *'),
                              items: _roles
                                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setDialogState(() => selectedRole = value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: phoneCtrl,
                              decoration: const InputDecoration(labelText: 'Phone Number'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: emailCtrl,
                              decoration: const InputDecoration(labelText: 'Email'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: employeeIdCtrl,
                              decoration: const InputDecoration(labelText: 'Employee ID'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: emergencyCtrl,
                              decoration: const InputDecoration(labelText: 'Emergency Contact'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: addressCtrl,
                        decoration: const InputDecoration(labelText: 'Address'),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: bloodCtrl,
                              decoration: const InputDecoration(labelText: 'Blood Group'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: genderCtrl,
                              decoration: const InputDecoration(labelText: 'Gender'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: heightCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Height (cm)'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: weightCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Weight (kg)'),
                            ),
                          ),
                        ],
                      ),
                      if (isEdit) ...[
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          value: ['Active', 'Inactive', 'Suspended'].contains(accountStatus)
                              ? accountStatus
                              : 'Active',
                          decoration: const InputDecoration(labelText: 'Account Status'),
                          items: const [
                            DropdownMenuItem(value: 'Active', child: Text('Active')),
                            DropdownMenuItem(value: 'Inactive', child: Text('Inactive')),
                            DropdownMenuItem(value: 'Suspended', child: Text('Suspended')),
                          ],
                          onChanged: (v) {
                            if (v != null) setDialogState(() => accountStatus = v);
                          },
                        ),
                      ],
                      if (isDoctor) ...[
                        const Divider(height: 28),
                        const Text(
                          'Doctor Details (Department & Specialization mandatory; rest can be edited later by Doctor)',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          value: selectedDepartment,
                          decoration: const InputDecoration(
                            labelText: 'Department *',
                          ),
                          items: deptOptions
                              .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setDialogState(() => selectedDepartment = v);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Specializations * (add one or more)',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 6),
                        if (specializations.isNotEmpty) ...[
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: specializations.map((s) {
                              return InputChip(
                                label: Text(s),
                                onDeleted: () {
                                  setDialogState(() => specializations.remove(s));
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 8),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: specInputCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Add Specialization',
                                  hintText: 'e.g., Interventional Cardiology',
                                ),
                                onSubmitted: (val) {
                                  final v = val.trim();
                                  if (v.isNotEmpty && !specializations.contains(v)) {
                                    setDialogState(() {
                                      specializations.add(v);
                                      specInputCtrl.clear();
                                    });
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.add, size: 18),
                              label: const Text('Add'),
                              onPressed: () {
                                final v = specInputCtrl.text.trim();
                                if (v.isNotEmpty && !specializations.contains(v)) {
                                  setDialogState(() {
                                    specializations.add(v);
                                    specInputCtrl.clear();
                                  });
                                }
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: desigCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Designation (optional)',
                                  hintText: 'e.g., Senior Consultant',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: expCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Experience Years (optional)',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: feeCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Consultation Fee (optional)',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: eduCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Education / Qualifications (optional)',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: bioCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Bio (optional)',
                          ),
                        ),
                        const SizedBox(height: 6),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Featured Doctor on Home / Doctors Page'),
                          value: isFeatured,
                          onChanged: (v) => setDialogState(() => isFeatured = v),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (fullNameCtrl.text.trim().isEmpty ||
                        usernameCtrl.text.trim().isEmpty ||
                        (!isEdit && passwordCtrl.text.trim().isEmpty)) {
                      setDialogState(() {
                        errorMsg = 'Full name, username, and password are required.';
                      });
                      return;
                    }
                    // Capture any typed specialization not yet clicked 'Add'
                    if (specInputCtrl.text.trim().isNotEmpty &&
                        !specializations.contains(specInputCtrl.text.trim())) {
                      specializations.add(specInputCtrl.text.trim());
                    }
                    if (isDoctor &&
                        (selectedDepartment.trim().isEmpty || specializations.isEmpty)) {
                      setDialogState(() {
                        errorMsg = 'Department and at least one Specialization are mandatory for Doctor accounts.';
                      });
                      return;
                    }

                    final extra = <String, dynamic>{
                      'employee_id': employeeIdCtrl.text.trim().isEmpty ? null : employeeIdCtrl.text.trim(),
                      'address': addressCtrl.text.trim().isEmpty ? null : addressCtrl.text.trim(),
                      'emergency_contact': emergencyCtrl.text.trim().isEmpty ? null : emergencyCtrl.text.trim(),
                      'blood_group': bloodCtrl.text.trim().isEmpty ? null : bloodCtrl.text.trim(),
                      'height_cm': double.tryParse(heightCtrl.text.trim()),
                      'weight_kg': double.tryParse(weightCtrl.text.trim()),
                      if (isDoctor) ...{
                        'department': selectedDepartment.trim(),
                        'specialization': HospitalDepartments.joinSpecializations(specializations),
                        'designation': desigCtrl.text.trim().isEmpty ? null : desigCtrl.text.trim(),
                        'experience_years': int.tryParse(expCtrl.text.trim()),
                        'consultation_fee': double.tryParse(feeCtrl.text.trim()),
                        'education': eduCtrl.text.trim().isEmpty ? null : eduCtrl.text.trim(),
                        'bio': bioCtrl.text.trim().isEmpty ? null : bioCtrl.text.trim(),
                        'is_featured': isFeatured,
                      },
                    };

                    try {
                      if (isEdit) {
                        final updateData = <String, dynamic>{
                          'full_name': fullNameCtrl.text.trim(),
                          'username': usernameCtrl.text.trim(),
                          'role': selectedRole,
                          'phone_number': phoneCtrl.text.trim(),
                          'email': emailCtrl.text.trim().toLowerCase(),
                          'gender': genderCtrl.text.trim(),
                          'account_status': accountStatus,
                          ...extra,
                        };
                        if (passwordCtrl.text.trim().isNotEmpty) {
                          updateData['password'] = passwordCtrl.text.trim();
                        }
                        await UserService.updateProfile(existingUser['id'], updateData);
                      } else {
                        await UserService.createUser(
                          fullName: fullNameCtrl.text.trim(),
                          username: usernameCtrl.text.trim(),
                          password: passwordCtrl.text.trim(),
                          role: selectedRole,
                          phoneNumber: phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim(),
                          email: emailCtrl.text.trim().isEmpty ? null : emailCtrl.text.trim().toLowerCase(),
                          extraFields: extra,
                        );
                      }

                      if (ctx.mounted) Navigator.pop(ctx);
                      _reloadUsers();
                    } catch (e) {
                      setDialogState(() => errorMsg = e.toString());
                    }
                  },
                  child: Text(isEdit ? 'Save Changes' : 'Create User'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _openEditForUser(int userId) async {
    try {
      final fullRecord = await UserService.getUser(userId);
      if (!mounted) return;
      await _showUserFormDialog(existingUser: fullRecord);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load user details: $e')),
        );
      }
    }
  }

  Future<void> _confirmDeleteUser(User user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete User'),
        content: Text('Delete ${user.fullName} (@${user.username})?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await UserService.deleteUser(user.id);
      _reloadUsers();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Users Management"),
        actions: [
          IconButton(
            tooltip: "Refresh",
            icon: const Icon(Icons.refresh),
            onPressed: _reloadUsers,
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: () => _showUserFormDialog(),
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
            return const Center(child: CircularProgressIndicator());
          }

          final allUsers = snapshot.data!;
          final filtered = allUsers.where((u) {
            final matchesRole = _roleFilter == 'All' || u.role == _roleFilter;
            final q = _searchQuery.trim().toLowerCase();
            final matchesSearch = q.isEmpty ||
                u.fullName.toLowerCase().contains(q) ||
                u.username.toLowerCase().contains(q) ||
                u.role.toLowerCase().contains(q) ||
                (u.email ?? '').toLowerCase().contains(q);
            return matchesRole && matchesSearch;
          }).toList();

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: 'Search by name, username, role, email...',
                        ),
                        onChanged: (v) => setState(() => _searchQuery = v),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 200,
                      child: DropdownButtonFormField<String>(
                        value: _roleFilter,
                        decoration: const InputDecoration(labelText: 'Filter Role'),
                        items: ['All', ..._roles]
                            .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _roleFilter = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text("ID")),
                          DataColumn(label: Text("Name")),
                          DataColumn(label: Text("Username")),
                          DataColumn(label: Text("Role")),
                          DataColumn(label: Text("Phone")),
                          DataColumn(label: Text("Email")),
                          DataColumn(label: Text("Actions")),
                        ],
                        rows: filtered.map((user) {
                          return DataRow(
                            cells: [
                              DataCell(Text(user.id.toString())),
                              DataCell(
                                Text(
                                  user.role == 'Doctor'
                                      ? UserService.formatDoctorName(user.fullName)
                                      : user.fullName,
                                ),
                              ),
                              DataCell(Text(user.username)),
                              DataCell(Text(user.role)),
                              DataCell(Text(user.phoneNumber ?? "")),
                              DataCell(Text(user.email ?? "")),
                              DataCell(
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: 'Edit all user details',
                                      icon: const Icon(Icons.edit_outlined),
                                      onPressed: () => _openEditForUser(user.id),
                                    ),
                                    IconButton(
                                      tooltip: 'Delete user',
                                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                      onPressed: () => _confirmDeleteUser(user),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
