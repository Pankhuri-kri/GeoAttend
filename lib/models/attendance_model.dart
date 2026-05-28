import 'package:cloud_firestore/cloud_firestore.dart';

enum AttendanceStatus { present, absent, late, halfDay }

class AttendanceSession {
  final DateTime checkIn;
  final DateTime? checkOut;

  AttendanceSession({
    required this.checkIn,
    this.checkOut,
  });

  int get durationMinutes {
    if (checkOut == null) return 0;
    return checkOut!.difference(checkIn).inMinutes;
  }

  Map<String, dynamic> toMap() => {
        'checkIn': Timestamp.fromDate(checkIn),
        'checkOut': checkOut != null ? Timestamp.fromDate(checkOut!) : null,
      };

  factory AttendanceSession.fromMap(Map<String, dynamic> map) {
    return AttendanceSession(
      checkIn: (map['checkIn'] as Timestamp).toDate(),
      checkOut: map['checkOut'] != null
          ? (map['checkOut'] as Timestamp).toDate()
          : null,
    );
  }
}

class AttendanceRecord {
  final String id;
  final String userId;
  final String userName;
  final String date; // 'YYYY-MM-DD'
  final List<AttendanceSession> sessions;

  final bool isManual;
  final String? locationId;
  final String? locationName;
  final AttendanceStatus status;
  final bool isFlagged;
  final String? flagReason;

  AttendanceRecord({
    required this.id,
    required this.userId,
    required this.userName,
    required this.date,
    required this.sessions,
    this.isManual = false,
    this.locationId,
    this.locationName,
    this.status = AttendanceStatus.present,
    this.isFlagged = false,
    this.flagReason,
  });

  int get totalWorkedMinutes =>
      sessions.fold(0, (sum, s) => sum + s.durationMinutes);

  String get totalWorkedFormatted {
    final h = totalWorkedMinutes ~/ 60;
    final m = totalWorkedMinutes % 60;
    return '${h}h ${m}m';
  }

  bool get isCheckedIn =>
      sessions.isNotEmpty && sessions.last.checkOut == null;

  factory AttendanceRecord.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    List<AttendanceSession> parsedSessions = [];
    try {
      final rawSessions = data['sessions'] as List<dynamic>? ?? [];
      parsedSessions = rawSessions
          .map((s) => AttendanceSession.fromMap(s as Map<String, dynamic>))
          .toList();
    } catch (_) {}

    return AttendanceRecord(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      date: data['date'] ?? '',
      sessions: parsedSessions,
      isManual: data['isManual'] ?? false,
      locationId: data['locationId'],
      locationName: data['locationName'],
      status: _parseStatus(data['status']),
      isFlagged: data['isFlagged'] ?? false,
      flagReason: data['flagReason'],
    );
  }

  static AttendanceStatus _parseStatus(String? s) {
    switch (s) {
      case 'late':
        return AttendanceStatus.late;
      case 'absent':
        return AttendanceStatus.absent;
      case 'halfDay':
        return AttendanceStatus.halfDay;
      default:
        return AttendanceStatus.present;
    }
  }

  Map<String, dynamic> toFirestore() => {
        'userId': userId,
        'userName': userName,
        'date': date,
        'sessions': sessions.map((s) => s.toMap()).toList(),
        'totalWorkedMinutes': totalWorkedMinutes,
        'isManual': isManual,
        'locationId': locationId,
        'locationName': locationName,
        'status': status.name,
        'isFlagged': isFlagged,
        'flagReason': flagReason,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
