import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:phia_farmer_survey/models/audit_log_model.dart';
import 'package:phia_farmer_survey/utils/logger.dart';
import 'package:phia_farmer_survey/utils/uuid_generator.dart';

/// Service for recording audit trail events in Firestore.
///
/// Audit logs are append-only and immutable. They record every significant
/// action performed in the application for accountability, compliance,
/// and donor reporting.
///
/// Audit logging is designed to be non-blocking — errors during logging
/// are silently caught and never crash the application.
class AuditService {
  AuditService._();
  static final AuditService instance = AuditService._();

  static const _tag = 'AuditService';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Records an audit event in Firestore.
  ///
  /// This method never throws — audit logging failures are logged locally
  /// but do not propagate to the calling code. This ensures that audit
  /// logging never interrupts the user's workflow.
  Future<void> logEvent({
    required String userId,
    required String userName,
    required String userRole,
    required String action,
    required String targetType,
    required String targetId,
    Map<String, dynamic>? details,
    String? deviceInfo,
  }) async {
    try {
      final logId = UuidGenerator.generate();
      final auditLog = AuditLogModel(
        logId: logId,
        userId: userId,
        userName: userName,
        userRole: userRole,
        action: action,
        targetType: targetType,
        targetId: targetId,
        details: details,
        deviceInfo: deviceInfo,
        timestamp: DateTime.now(),
      );

      await _firestore
          .collection('audit_logs')
          .doc(logId)
          .set(auditLog.toFirestore());

      AppLogger.debug(_tag, 'Audit log recorded: $action on $targetType/$targetId');
    } catch (e, stack) {
      // Audit logging should NEVER crash the app.
      // If we're offline, Firestore SDK will cache and sync later.
      // If there's a genuine error, we log it locally for debugging.
      AppLogger.error(_tag, 'Failed to record audit log: $action', e, stack);
    }
  }

  /// Retrieves paginated audit logs, ordered by most recent first.
  ///
  /// Use [lastDocument] for cursor-based pagination by passing the
  /// last DocumentSnapshot from the previous query.
  Future<List<AuditLogModel>> getAuditLogs({
    int limit = 50,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query query = _firestore
          .collection('audit_logs')
          .orderBy('timestamp', descending: true)
          .limit(limit);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      final snapshot = await query.get();

      return snapshot.docs.map((doc) {
        return AuditLogModel.fromFirestore(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to fetch audit logs', e, stack);
      throw 'Failed to load audit logs. Please check your connection.';
    }
  }

  /// Retrieves audit logs filtered by a specific user.
  Future<List<AuditLogModel>> getAuditLogsByUser(
    String userId, {
    int limit = 50,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query query = _firestore
          .collection('audit_logs')
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .limit(limit);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      final snapshot = await query.get();

      return snapshot.docs.map((doc) {
        return AuditLogModel.fromFirestore(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to fetch user audit logs', e, stack);
      throw 'Failed to load audit logs.';
    }
  }

  /// Retrieves audit logs filtered by action type.
  Future<List<AuditLogModel>> getAuditLogsByAction(
    String action, {
    int limit = 50,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('audit_logs')
          .where('action', isEqualTo: action)
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) {
        return AuditLogModel.fromFirestore(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to fetch audit logs by action', e, stack);
      throw 'Failed to load audit logs.';
    }
  }
}
