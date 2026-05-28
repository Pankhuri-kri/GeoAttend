import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geopunch/models/user_model.dart';
import 'package:geopunch/utils/app_theme.dart';

class EmployeeManagementScreen extends StatelessWidget {
  final String employerId;

  const EmployeeManagementScreen({
    super.key,
    required this.employerId,
  });

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Employees"),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: db
            .collection('users')
            .where('role', isEqualTo: 'employee')
            .snapshots(),
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final employees = snapshot.data?.docs ?? [];

          if (employees.isEmpty) {
            return const Center(
              child: Text("No employees found"),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: employees.length,
            itemBuilder: (context, index) {

              final user = UserModel.fromFirestore(employees[index]);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [

                    /// Avatar
                    CircleAvatar(
                      radius: 20,
                      backgroundColor:
                      AppTheme.primaryBlue.withOpacity(0.1),
                      child: Text(
                        user.name[0].toUpperCase(),
                        style: const TextStyle(
                          color: AppTheme.primaryBlue,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    /// Name + Email
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Text(
                            user.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          Text(
                            user.email,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),

                          /// Assigned Location ID (optional display)
                          if (user.assignedLocationId != null)
                            Text(
                              "Assigned: ${user.assignedLocationId}",
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.primaryBlue,
                              ),
                            ),

                        ],
                      ),
                    ),

                    /// Assign Office Button
                    IconButton(
                      icon: const Icon(Icons.location_on_outlined),
                      tooltip: "Assign Office",
                      onPressed: () {
                        _assignLocationDialog(context, user);
                      },
                    ),

                    /// Delete Button
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: "Delete Employee",
                      onPressed: () async {
                        await db
                            .collection('users')
                            .doc(user.uid)
                            .delete();
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// ---------------- ASSIGN LOCATION ----------------
  void _assignLocationDialog(BuildContext context, UserModel user) async {
    final db = FirebaseFirestore.instance;

    String? selectedLocationId;

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Assign Office to ${user.name}"),
          content: StreamBuilder<QuerySnapshot>(
            stream: db
                .collection('locations')
                .where('employerId', isEqualTo: employerId)
                .snapshots(),
            builder: (context, snapshot) {

              if (!snapshot.hasData) {
                return const CircularProgressIndicator();
              }

              final locations = snapshot.data!.docs;

              if (locations.isEmpty) {
                return const Text("No office locations found");
              }

              return DropdownButtonFormField<String>(
                hint: const Text("Select Office"),
                items: locations.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return DropdownMenuItem(
                    value: doc.id,
                    child: Text(data['name'] ?? ''),
                  );
                }).toList(),
                onChanged: (v) {
                  selectedLocationId = v;
                },
              );
            },
          ),
          actions: [

            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () async {

                if (selectedLocationId == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Select a location")),
                  );
                  return;
                }

                try {
                  await db.collection('users').doc(user.uid).update({
                    'assignedLocationId': selectedLocationId,
                  });

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Office assigned")),
                    );
                    Navigator.pop(context);
                  }

                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Error: $e")),
                  );
                }
              },
              child: const Text("Assign"),
            ),

          ],
        );
      },
    );
  }
}