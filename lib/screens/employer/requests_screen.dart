import 'package:flutter/material.dart';
import 'package:geopunch/models/request_model.dart';
import 'package:geopunch/services/attendance_service.dart';
import 'package:geopunch/utils/app_theme.dart';

class RequestsScreen extends StatelessWidget {
  final String employerId;

  const RequestsScreen({
    super.key,
    required this.employerId,
  });

  @override
  Widget build(BuildContext context) {
    final service = AttendanceService();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Manual Requests"),
      ),
      body: StreamBuilder<List<ManualRequest>>(
        stream: service.getPendingRequests(),
        builder: (context, snapshot) {
          final requests = snapshot.data ?? [];

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (requests.isEmpty) {
            return const Center(
              child: Text("No pending requests"),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final req = requests[index];

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor:
                          AppTheme.primaryBlue.withOpacity(0.1),
                          child: Text(
                            req.userName[0].toUpperCase(),
                            style: const TextStyle(
                              color: AppTheme.primaryBlue,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                req.userName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                req.userEmail,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Text(
                      "Type: ${req.type.name}",
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      "Reason: ${req.reason}",
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [

                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              await service.reviewRequest(
                                req.id,
                                RequestStatus.approved,
                                employerId,
                                null,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.accentGreen,
                            ),
                            child: const Text("Approve"),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              await service.reviewRequest(
                                req.id,
                                RequestStatus.rejected,
                                employerId,
                                null,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.accentRed,
                            ),
                            child: const Text("Reject"),
                          ),
                        ),
                      ],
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