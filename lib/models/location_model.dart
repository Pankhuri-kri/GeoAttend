import 'package:cloud_firestore/cloud_firestore.dart';

class OfficeLocation {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final double radiusMeters;

  final String? employerId;
  final String? address;
  final String? city;

  final bool isActive;

  final TimeOfDay? startTime;
  final TimeOfDay? endTime;

  OfficeLocation({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.radiusMeters = 100,
    this.employerId,
    this.address,
    this.city,
    this.isActive = true,
    this.startTime,
    this.endTime,
  });

  factory OfficeLocation.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return OfficeLocation(
      id: doc.id,
      name: data['name'] ?? '',
      latitude: (data['latitude'] as num).toDouble(),
      longitude: (data['longitude'] as num).toDouble(),
      radiusMeters: (data['radiusMeters'] as num?)?.toDouble() ?? 100.0,
      employerId: data['employerId'],
      address: data['address'],
      city: data['city'],
      isActive: data['isActive'] ?? true,
      startTime: data['startHour'] != null
          ? TimeOfDay(
        hour: data['startHour'],
        minute: data['startMinute'] ?? 0,
      )
          : null,
      endTime: data['endHour'] != null
          ? TimeOfDay(
        hour: data['endHour'],
        minute: data['endMinute'] ?? 0,
      )
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'radiusMeters': radiusMeters,
      'employerId': employerId,
      'address': address,
      'city': city,
      'isActive': isActive,
      'startHour': startTime?.hour,
      'startMinute': startTime?.minute,
      'endHour': endTime?.hour,
      'endMinute': endTime?.minute,
    };
  }
}

class TimeOfDay {
  final int hour;
  final int minute;

  const TimeOfDay({
    required this.hour,
    required this.minute,
  });

  @override
  String toString() {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}