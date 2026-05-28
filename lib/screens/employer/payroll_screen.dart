import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geopunch/models/attendance_model.dart';
import 'package:geopunch/utils/app_theme.dart';

class PayrollScreen extends StatelessWidget {
  final String employerId;

  const PayrollScreen({
    super.key,
    required this.employerId,
  });

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Payroll Summary"),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: db.collection('attendance').snapshots(),
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          final Map<String, List<AttendanceRecord>> byEmployee = {};

          for (final doc in docs) {
            final record = AttendanceRecord.fromFirestore(doc);

            byEmployee.putIfAbsent(record.userId, () => []).add(record);
          }

          if (byEmployee.isEmpty) {
            return const Center(
              child: Text("No payroll data"),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: byEmployee.entries.map((entry) {

              final records = entry.value;

              final userName = records.first.userName;

              int totalMinutes = 0;

              for (final r in records) {
                totalMinutes += r.totalWorkedMinutes;
              }

              final hours = totalMinutes ~/ 60;
              final mins = totalMinutes % 60;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [

                    CircleAvatar(
                      radius: 18,
                      backgroundColor:
                      AppTheme.primaryBlue.withOpacity(0.1),
                      child: Text(
                        userName[0].toUpperCase(),
                        style: const TextStyle(
                          color: AppTheme.primaryBlue,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Text(
                            userName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          Text(
                            "${records.length} work days",
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Text(
                      "${hours}h ${mins}m",
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}