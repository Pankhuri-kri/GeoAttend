import 'package:cloud_firestore/cloud_firestore.dart';

enum RequestStatus { pending, approved, rejected }

enum RequestType {
  missingCheckIn,
  missingCheckOut,
  wrongLocation,
  other,
}

class ManualRequest {
  final String id;
  final String userId;
  final String userName;
  final String userEmail;

  final String date;
  final RequestType type;
  final String reason;

  final RequestStatus status;

  final DateTime? requestedCheckIn;
  final DateTime? requestedCheckOut;

  final String? reviewedBy;
  final String? reviewNote;

  final DateTime createdAt;
  final DateTime? reviewedAt;

  ManualRequest({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.date,
    required this.type,
    required this.reason,
    this.status = RequestStatus.pending,
    this.requestedCheckIn,
    this.requestedCheckOut,
    this.reviewedBy,
    this.reviewNote,
    required this.createdAt,
    this.reviewedAt,
  });

  factory ManualRequest.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return ManualRequest(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      userEmail: data['userEmail'] ?? '',
      date: data['date'] ?? '',
      type: _parseType(data['type']),
      reason: data['reason'] ?? '',
      status: _parseStatus(data['status']),
      requestedCheckIn: data['requestedCheckIn'] != null
          ? (data['requestedCheckIn'] as Timestamp).toDate()
          : null,
      requestedCheckOut: data['requestedCheckOut'] != null
          ? (data['requestedCheckOut'] as Timestamp).toDate()
          : null,
      reviewedBy: data['reviewedBy'],
      reviewNote: data['reviewNote'],
      createdAt:
      (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      reviewedAt: data['reviewedAt'] != null
          ? (data['reviewedAt'] as Timestamp).toDate()
          : null,
    );
  }

  static RequestStatus _parseStatus(String? s) {
    switch (s) {
      case 'approved':
        return RequestStatus.approved;
      case 'rejected':
        return RequestStatus.rejected;
      default:
        return RequestStatus.pending;
    }
  }

  static RequestType _parseType(String? t) {
    switch (t) {
      case 'missingCheckOut':
        return RequestType.missingCheckOut;
      case 'wrongLocation':
        return RequestType.wrongLocation;
      case 'other':
        return RequestType.other;
      default:
        return RequestType.missingCheckIn;
    }
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'date': date,
      'type': type.name,
      'reason': reason,
      'status': status.name,
      'requestedCheckIn': requestedCheckIn != null
          ? Timestamp.fromDate(requestedCheckIn!)
          : null,
      'requestedCheckOut': requestedCheckOut != null
          ? Timestamp.fromDate(requestedCheckOut!)
          : null,
      'reviewedBy': reviewedBy,
      'reviewNote': reviewNote,
      'createdAt': Timestamp.fromDate(createdAt),
      'reviewedAt': reviewedAt != null
          ? Timestamp.fromDate(reviewedAt!)
          : null,
    };
  }
}