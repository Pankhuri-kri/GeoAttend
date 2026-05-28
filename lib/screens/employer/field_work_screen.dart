import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import 'package:geopunch/utils/app_theme.dart';

class FieldWorkScreen extends StatefulWidget {
  final String employerId;

  const FieldWorkScreen({
    super.key,
    required this.employerId,
  });

  @override
  State<FieldWorkScreen> createState() => _FieldWorkScreenState();
}

class _FieldWorkScreenState extends State<FieldWorkScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> _createAssignmentDialog() async {
    final employeeCtrl = TextEditingController();
    final clientCtrl = TextEditingController();
    final latCtrl = TextEditingController();
    final lngCtrl = TextEditingController();
    final radiusCtrl = TextEditingController(text: "80");

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Assign Field Work"),
          content: SingleChildScrollView(
            child: Column(
              children: [

                TextField(
                  controller: employeeCtrl,
                  decoration: const InputDecoration(
                    labelText: "Employee User ID",
                  ),
                ),

                TextField(
                  controller: clientCtrl,
                  decoration: const InputDecoration(
                    labelText: "Client Name",
                  ),
                ),

                TextField(
                  controller: latCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Latitude",
                  ),
                ),

                TextField(
                  controller: lngCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Longitude",
                  ),
                ),

                TextField(
                  controller: radiusCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Radius (meters)",
                  ),
                ),
              ],
            ),
          ),
          actions: [

            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () async {

                final id = const Uuid().v4();

                await _db.collection("field_assignments").doc(id).set({
                  "id": id,
                  "userId": employeeCtrl.text.trim(),
                  "clientName": clientCtrl.text.trim(),
                  "latitude": double.parse(latCtrl.text),
                  "longitude": double.parse(lngCtrl.text),
                  "radiusMeters": double.parse(radiusCtrl.text),
                  "isActive": true,
                  "createdAt": FieldValue.serverTimestamp(),
                });

                if (mounted) Navigator.pop(context);
              },
              child: const Text("Assign"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _endAssignment(String id) async {
    await _db.collection("field_assignments").doc(id).update({
      "isActive": false,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Field Work Assignments"),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primaryBlue,
        onPressed: _createAssignmentDialog,
        child: const Icon(Icons.add),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: _db
            .collection("field_assignments")
            .where("isActive", isEqualTo: true)
            .snapshots(),
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final assignments = snapshot.data?.docs ?? [];

          if (assignments.isEmpty) {
            return const Center(
              child: Text("No active field assignments"),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: assignments.length,
            itemBuilder: (context, index) {

              final data = assignments[index].data() as Map<String, dynamic>;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [

                    const Icon(
                      Icons.work_outline_rounded,
                      color: AppTheme.accentOrange,
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Text(
                            data["clientName"] ?? "",
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          Text(
                            "Employee: ${data["userId"]}",
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    TextButton(
                      onPressed: () => _endAssignment(data["id"]),
                      child: const Text("End"),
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
}