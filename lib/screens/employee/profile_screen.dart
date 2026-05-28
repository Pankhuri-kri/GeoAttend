import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geopunch/models/user_model.dart';
import 'package:geopunch/services/auth_service.dart';
import 'package:geopunch/services/attendance_service.dart';
import 'package:geopunch/services/location_service.dart';
import 'package:geopunch/screens/auth/login_screen.dart';
import 'package:geopunch/utils/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  final UserModel user;

  const ProfileScreen({super.key, required this.user});

  Future<void> _logout(BuildContext context) async {
    // Show confirmation
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text(
            'You will be checked out if currently checked in. Continue?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentRed),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    // 1. Stop location tracking
    LocationService().stopTracking();

    // 2. Check out if currently checked in
    try {
      final isIn =
          await AttendanceService().isCurrentlyCheckedIn(user.uid);
      if (isIn) {
        await AttendanceService().checkOut(user.uid);
        print('✅ Checked out on logout');
      }
    } catch (e) {
      print('⚠️ Could not check out on logout: $e');
    }

    // 3. Sign out from Firebase
    await AuthService().logout();

    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: Column(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: AppTheme.primaryBlue,
                child: Text(
                  user.name[0].toUpperCase(),
                  style: const TextStyle(
                    fontSize: 28,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(user.name,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(user.email,
                  style:
                      const TextStyle(color: AppTheme.textSecondary)),
            ],
          ),
        ),

        const SizedBox(height: 30),

        _ProfileTile(
          icon: Icons.badge_outlined,
          title: 'Role',
          value: user.role.name[0].toUpperCase() +
              user.role.name.substring(1),
        ),

        // Fetch and show the actual office name
        if (user.assignedLocationId != null)
          FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance
                .collection('locations')
                .doc(user.assignedLocationId)
                .get(),
            builder: (context, snapshot) {
              String officeName = 'Loading...';
              if (snapshot.hasData && snapshot.data!.exists) {
                final data =
                    snapshot.data!.data() as Map<String, dynamic>;
                officeName = data['name'] ?? 'Unknown';
              } else if (snapshot.hasError ||
                  (snapshot.hasData && !snapshot.data!.exists)) {
                officeName = 'Not found';
              }
              return _ProfileTile(
                icon: Icons.location_on_outlined,
                title: 'Assigned Office',
                value: officeName,
              );
            },
          )
        else
          const _ProfileTile(
            icon: Icons.location_on_outlined,
            title: 'Assigned Office',
            value: 'Not assigned',
          ),

        _ProfileTile(
          icon: Icons.phone_android_outlined,
          title: 'Device ID',
          value: user.deviceId ?? 'Unknown',
        ),

        const SizedBox(height: 30),

        ElevatedButton.icon(
          onPressed: () => _logout(context),
          icon: const Icon(Icons.logout),
          label: const Text('Logout'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.accentRed,
          ),
        ),
      ],
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryBlue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary)),
                Text(value,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
