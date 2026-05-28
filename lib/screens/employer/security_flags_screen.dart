import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:geopunch/utils/app_theme.dart';

class SecurityFlagsScreen extends StatelessWidget {
  const SecurityFlagsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Security Flags"),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: db
            .collection('security_flags')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final flags = snapshot.data?.docs ?? [];

          if (flags.isEmpty) {
            return const Center(
              child: Text("No suspicious activity detected"),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: flags.length,
            itemBuilder: (context, index) {

              final data = flags[index].data() as Map<String, dynamic>;

              final userId = data["userId"] ?? "";
              final reason = data["reason"] ?? "";

              final timestamp = data["timestamp"] != null
                  ? DateFormat('dd MMM yyyy • hh:mm a')
                  .format((data["timestamp"] as Timestamp).toDate())
                  : "";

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
                      Icons.warning_amber_rounded,
                      color: AppTheme.accentRed,
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Text(
                            reason,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 2),

                          Text(
                            "User: $userId",
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),

                          Text(
                            timestamp,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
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