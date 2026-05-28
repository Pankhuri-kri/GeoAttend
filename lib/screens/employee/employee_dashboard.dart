import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import 'package:geopunch/models/user_model.dart';
import 'package:geopunch/models/location_model.dart';

import 'package:geopunch/screens/employee/attendance_history_screen.dart';
import 'package:geopunch/screens/employee/manual_request_screen.dart';
import 'package:geopunch/screens/employee/qr_scanner_screen.dart';
import 'package:geopunch/screens/employee/profile_screen.dart';

import 'package:geopunch/services/location_service.dart';
import 'package:geopunch/services/attendance_service.dart';
import 'package:geopunch/services/notification_service.dart';
import 'package:geopunch/utils/app_theme.dart';

class EmployeeDashboard extends StatefulWidget {
  final UserModel user;
  const EmployeeDashboard({super.key, required this.user});

  @override
  State<EmployeeDashboard> createState() => _EmployeeDashboardState();
}

class _EmployeeDashboardState extends State<EmployeeDashboard> {
  int _tab = 0;
  bool? _isInsideGeofence; // null = unknown
  String _officeName = '';

  @override
  void initState() {
    super.initState();
    _startTracking();
  }

  Future<void> _startTracking() async {
    final locationService = LocationService();

    final granted = await locationService.requestPermissions();
    if (!granted) return;

    final enabled = await locationService.isLocationEnabled();
    if (!enabled) {
      await NotificationService.showLocationOffReminder();
      return;
    }

    if (widget.user.assignedLocationId == null) return;

    final office = await locationService
        .getUserOfficeLocation(widget.user.assignedLocationId!);
    if (office == null) return;

    if (mounted) setState(() => _officeName = office.name);

    locationService.onStatusChanged = (isInside) {
      if (mounted) setState(() => _isInsideGeofence = isInside);
    };

    await locationService.startTracking(widget.user, office);
  }

  @override
  void dispose() {
    LocationService().stopTracking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('GeoPunch')),
      body: IndexedStack(
        index: _tab,
        children: [
          _HomeTab(
            user: widget.user,
            isInsideGeofence: _isInsideGeofence,
            officeName: _officeName,
          ),
          AttendanceHistoryScreen(userId: widget.user.uid),
          ProfileScreen(user: widget.user),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.history), label: 'History'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

// ─── Home Tab ─────────────────────────────────────────────────────────────────
class _HomeTab extends StatelessWidget {
  final UserModel user;
  final bool? isInsideGeofence;
  final String officeName;

  const _HomeTab({
    required this.user,
    required this.isInsideGeofence,
    required this.officeName,
  });

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 10),

        // Welcome
        Text(
          'Welcome, ${user.name}',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 4),

        Text(
          DateFormat('EEEE, dd MMMM yyyy').format(DateTime.now()),
          style: const TextStyle(color: AppTheme.textSecondary),
        ),

        const SizedBox(height: 20),

        // ── Geofence status badge ──────────────────────────
        _GeofenceStatusCard(
          isInsideGeofence: isInsideGeofence,
          officeName: officeName,
        ),

        const SizedBox(height: 16),

        // ── Today's live attendance status ─────────────────
        StreamBuilder<Map<String, dynamic>?>(
          stream: AttendanceService().getTodayStatus(user.uid),
          builder: (context, snapshot) {
            final data = snapshot.data;

            if (data == null) {
              return _statusCard(
                  'Not checked in today', Colors.grey, Icons.info_outline);
            }

            final sessions = (data['sessions'] as List<dynamic>? ?? []);
            final isCheckedIn = sessions.isNotEmpty &&
                sessions.last['checkOut'] == null;

            if (isCheckedIn) {
              final lastCheckIn =
                  (sessions.last['checkIn'] as Timestamp).toDate();
              final timeStr =
                  DateFormat('hh:mm a').format(lastCheckIn);
              return _statusCard(
                  'Checked IN at $timeStr', Colors.green, Icons.login);
            } else {
              // Find last checkout
              String checkoutStr = '';
              if (sessions.isNotEmpty &&
                  sessions.last['checkOut'] != null) {
                final co =
                    (sessions.last['checkOut'] as Timestamp).toDate();
                checkoutStr = DateFormat('hh:mm a').format(co);
              }

              // Calculate total worked today
              int totalMins = 0;
              for (final s in sessions) {
                if (s['checkOut'] != null) {
                  final ci = (s['checkIn'] as Timestamp).toDate();
                  final co = (s['checkOut'] as Timestamp).toDate();
                  totalMins += co.difference(ci).inMinutes;
                }
              }
              final h = totalMins ~/ 60;
              final m = totalMins % 60;
              final totalStr =
                  totalMins > 0 ? '  •  ${h}h ${m}m today' : '';

              return _statusCard(
                checkoutStr.isNotEmpty
                    ? 'Checked OUT at $checkoutStr$totalStr'
                    : 'Checked out$totalStr',
                Colors.red,
                Icons.logout,
              );
            }
          },
        ),

        const SizedBox(height: 24),

        // ── Today's sessions summary ───────────────────────
        StreamBuilder<Map<String, dynamic>?>(
          stream: AttendanceService().getTodayStatus(user.uid),
          builder: (context, snapshot) {
            final data = snapshot.data;
            final sessions =
                (data?['sessions'] as List<dynamic>? ?? []);
            if (sessions.isEmpty) return const SizedBox.shrink();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Today's Sessions",
                  style: TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15),
                ),
                const SizedBox(height: 8),
                ...sessions.asMap().entries.map((entry) {
                  final i = entry.key;
                  final s = entry.value;
                  final ci =
                      (s['checkIn'] as Timestamp).toDate();
                  final co = s['checkOut'] != null
                      ? (s['checkOut'] as Timestamp).toDate()
                      : null;
                  final dur = co != null
                      ? co.difference(ci).inMinutes
                      : null;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Text(
                          'Session ${i + 1}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          DateFormat('hh:mm a').format(ci),
                          style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.w500),
                        ),
                        const Text(' → ',
                            style: TextStyle(
                                color: AppTheme.textSecondary)),
                        Text(
                          co != null
                              ? DateFormat('hh:mm a').format(co)
                              : 'Active',
                          style: TextStyle(
                            color: co != null
                                ? Colors.red
                                : Colors.orange,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        if (dur != null)
                          Text(
                            '${dur ~/ 60}h ${dur % 60}m',
                            style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12),
                          ),
                      ],
                    ),
                  );
                }),
              ],
            );
          },
        ),

        const SizedBox(height: 24),

        // ── Action Buttons ─────────────────────────────────
        ElevatedButton.icon(
          icon: const Icon(Icons.qr_code_scanner),
          label: const Text('Scan QR Attendance'),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => QrScannerScreen(
                userId: user.uid,
                userName: user.name,
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        OutlinedButton.icon(
          icon: const Icon(Icons.edit),
          label: const Text('Manual Request'),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ManualRequestScreen(user: user),
            ),
          ),
        ),
      ],
    );
  }

  Widget _statusCard(String text, Color color, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: color, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Geofence Status Card ──────────────────────────────────────────────────────
class _GeofenceStatusCard extends StatelessWidget {
  final bool? isInsideGeofence;
  final String officeName;

  const _GeofenceStatusCard({
    required this.isInsideGeofence,
    required this.officeName,
  });

  @override
  Widget build(BuildContext context) {
    if (isInsideGeofence == null) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Text('Locating...', style: TextStyle(color: AppTheme.textSecondary)),
          ],
        ),
      );
    }

    final inside = isInsideGeofence!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: (inside ? Colors.green : Colors.orange).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: (inside ? Colors.green : Colors.orange).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            inside ? Icons.location_on : Icons.location_off,
            color: inside ? Colors.green : Colors.orange,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              inside
                  ? 'Inside ${officeName.isNotEmpty ? officeName : 'office'}'
                  : 'Outside office area',
              style: TextStyle(
                color: inside ? Colors.green : Colors.orange,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
