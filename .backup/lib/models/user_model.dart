import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents an application user (admin or staff).
class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String? phoneNumber;
  final String role;
  final bool isActive;
  final DateTime? lastLoginAt;
  final DateTime? lastSyncAt;
  final int pendingSyncCount;
  final int totalSurveys;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? createdBy;

  const UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    this.phoneNumber,
    required this.role,
    this.isActive = true,
    this.lastLoginAt,
    this.lastSyncAt,
    this.pendingSyncCount = 0,
    this.totalSurveys = 0,
    required this.createdAt,
    required this.updatedAt,
    this.createdBy,
  });

  /// Creates a copy of this UserModel with the given fields replaced.
  UserModel copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? phoneNumber,
    String? role,
    bool? isActive,
    DateTime? lastLoginAt,
    DateTime? lastSyncAt,
    int? pendingSyncCount,
    int? totalSurveys,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      pendingSyncCount: pendingSyncCount ?? this.pendingSyncCount,
      totalSurveys: totalSurveys ?? this.totalSurveys,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
    );
  }

  /// Converts this UserModel to a Map suitable for SQLite storage.
  /// Includes a cachedAt field with the current timestamp.
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'phoneNumber': phoneNumber,
      'role': role,
      'isActive': isActive ? 1 : 0,
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'lastSyncAt': lastSyncAt?.toIso8601String(),
      'pendingSyncCount': pendingSyncCount,
      'totalSurveys': totalSurveys,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'createdBy': createdBy,
      'cachedAt': DateTime.now().toIso8601String(),
    };
  }

  /// Creates a UserModel from a SQLite Map.
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] as String,
      email: map['email'] as String,
      displayName: map['displayName'] as String,
      phoneNumber: map['phoneNumber'] as String?,
      role: map['role'] as String,
      isActive: (map['isActive'] as int? ?? 1) == 1,
      lastLoginAt: map['lastLoginAt'] != null
          ? DateTime.parse(map['lastLoginAt'] as String)
          : null,
      lastSyncAt: map['lastSyncAt'] != null
          ? DateTime.parse(map['lastSyncAt'] as String)
          : null,
      pendingSyncCount: map['pendingSyncCount'] as int? ?? 0,
      totalSurveys: map['totalSurveys'] as int? ?? 0,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      createdBy: map['createdBy'] as String?,
    );
  }

  /// Converts this UserModel to a Map suitable for Firestore storage.
  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'phoneNumber': phoneNumber,
      'role': role,
      'isActive': isActive,
      'lastLoginAt': lastLoginAt != null ? Timestamp.fromDate(lastLoginAt!) : null,
      'lastSyncAt': lastSyncAt != null ? Timestamp.fromDate(lastSyncAt!) : null,
      'pendingSyncCount': pendingSyncCount,
      'totalSurveys': totalSurveys,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'createdBy': createdBy,
    };
  }

  /// Creates a UserModel from Firestore document data.
  factory UserModel.fromFirestore(Map<String, dynamic> data, String docId) {
    return UserModel(
      uid: docId,
      email: data['email'] as String? ?? '',
      displayName: data['displayName'] as String? ?? '',
      phoneNumber: data['phoneNumber'] as String?,
      role: data['role'] as String? ?? 'staff',
      isActive: data['isActive'] as bool? ?? true,
      lastLoginAt: (data['lastLoginAt'] as Timestamp?)?.toDate(),
      lastSyncAt: (data['lastSyncAt'] as Timestamp?)?.toDate(),
      pendingSyncCount: data['pendingSyncCount'] as int? ?? 0,
      totalSurveys: data['totalSurveys'] as int? ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdBy: data['createdBy'] as String?,
    );
  }

  /// Returns true if the user has admin role.
  bool get isAdmin => role == 'admin';

  /// Returns true if the user has staff role.
  bool get isStaff => role == 'staff';
}
