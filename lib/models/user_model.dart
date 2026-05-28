import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { employee, employer }

class UserModel {
  final String uid;
  final String name;
  final String email;
  final UserRole role;
  final String? assignedLocationId;
  final String? deviceId;
  final String? fcmToken;
  final String? officeId;
  final bool isActive;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.assignedLocationId,
    this.deviceId,
    this.fcmToken,
    this.officeId,
    this.isActive = true,
    required this.createdAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return UserModel(
      uid: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] == 'employer'
          ? UserRole.employer
          : UserRole.employee,
      assignedLocationId: data['assignedLocationId'],
      deviceId: data['deviceId'],
      fcmToken: data['fcmToken'],
      officeId: data['officeId'],
      isActive: data['isActive'] ?? true,
      createdAt:
      (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'role': role == UserRole.employer ? 'employer' : 'employee',
      'assignedLocationId': assignedLocationId,
      'deviceId': deviceId,
      'fcmToken': fcmToken,
      'officeId': officeId,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  UserModel copyWith({
    String? name,
    String? email,
    UserRole? role,
    String? assignedLocationId,
    String? deviceId,
    String? fcmToken,
    String? officeId,
    bool? isActive,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      assignedLocationId:
      assignedLocationId ?? this.assignedLocationId,
      deviceId: deviceId ?? this.deviceId,
      fcmToken: fcmToken ?? this.fcmToken,
      officeId: officeId ?? this.officeId,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
    );
  }
}