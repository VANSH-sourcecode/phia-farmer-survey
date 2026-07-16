import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents an audit log entry for tracking user actions.
class AuditLog {
  final String logId;
  final String userId;
  final String userName;
  final String userRole;
  final String action;
  final String targetType;
  final String targetId;
  final Map<String, dynamic>? details;
  final String? deviceInfo;
  final DateTime timestamp;

  const AuditLog({
    required this.logId,
    required this.userId,
    required this.userName,
    required this.userRole,
    required this.action,
    required this.targetType,
    required this.targetId,
    this.details,
    this.deviceInfo,
    required this.timestamp,
  });

  /// Converts this AuditLog to a Map suitable for Firestore storage.
  Map<String, dynamic> toFirestore() {
    return {
      'logId': logId,
      'userId': userId,
      'userName': userName,
      'userRole': userRole,
      'action': action,
      'targetType': targetType,
      'targetId': targetId,
      'details': details,
      'deviceInfo': deviceInfo,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  /// Creates an AuditLog from Firestore document data.
  factory AuditLog.fromFirestore(Map<String, dynamic> data, String docId) {
    return AuditLog(
      logId: docId,
      userId: data['userId'] as String? ?? '',
      userName: data['userName'] as String? ?? '',
      userRole: data['userRole'] as String? ?? '',
      action: data['action'] as String? ?? '',
      targetType: data['targetType'] as String? ?? '',
      targetId: data['targetId'] as String? ?? '',
      details: data['details'] != null
          ? Map<String, dynamic>.from(data['details'] as Map)
          : null,
      deviceInfo: data['deviceInfo'] as String?,
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

/// Static constants for audit action types.
class AuditAction {
  AuditAction._();

  static const String surveyCreated = 'survey_created';
  static const String surveyUpdated = 'survey_updated';
  static const String surveySubmitted = 'survey_submitted';
  static const String surveyDeleted = 'survey_deleted';
  static const String surveyRestored = 'survey_restored';
  static const String surveyPermanentlyDeleted = 'survey_permanently_deleted';
  static const String staffCreated = 'staff_created';
  static const String staffUpdated = 'staff_updated';
  static const String staffActivated = 'staff_activated';
  static const String staffDeactivated = 'staff_deactivated';
  static const String passwordReset = 'password_reset';
  static const String login = 'login';
  static const String logout = 'logout';
}

/// Typedef so services can reference [AuditLogModel].
typedef AuditLogModel = AuditLog;
