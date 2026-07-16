import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a farmer survey record.
class Survey {
  final String surveyId;
  final String farmerName;
  final String? fatherName;
  final String gender;
  final String mobileNumber;
  final String? aadhaarNumber;

  final String village;
  final String panchayat;
  final String block;
  final String district;
  final String state;

  final double landArea;
  final String landUnit;
  final String primaryCrop;

  final double? latitude;
  final double? longitude;

  final String? photoLocalPath;
  final String? photoUrl;
  final String? photoStoragePath;

  final String? remarks;
  final String status;
  final String syncStatus;

  final bool isDeleted;
  final DateTime? deletedAt;
  final String? deletedBy;

  final int syncAttempts;
  final String? lastSyncError;

  final String createdBy;
  final String createdByName;
  final String createdByEmail;
  final String createdByRole;

  final String? updatedBy;
  final String? updatedByName;

  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? submittedAt;
  final DateTime? lastSyncedAt;

  const Survey({
    required this.surveyId,
    required this.farmerName,
    this.fatherName,
    required this.gender,
    required this.mobileNumber,
    this.aadhaarNumber,
    required this.village,
    required this.panchayat,
    required this.block,
    this.district = 'Pathankot',
    this.state = 'Punjab',
    required this.landArea,
    required this.landUnit,
    required this.primaryCrop,
    this.latitude,
    this.longitude,
    this.photoLocalPath,
    this.photoUrl,
    this.photoStoragePath,
    this.remarks,
    this.status = 'draft',
    this.syncStatus = 'local',
    this.isDeleted = false,
    this.deletedAt,
    this.deletedBy,
    this.syncAttempts = 0,
    this.lastSyncError,
    required this.createdBy,
    required this.createdByName,
    required this.createdByEmail,
    this.createdByRole = 'staff',
    this.updatedBy,
    this.updatedByName,
    required this.createdAt,
    required this.updatedAt,
    this.submittedAt,
    this.lastSyncedAt,
  });

  /// Creates a copy of this Survey with the given fields replaced.
  Survey copyWith({
    String? surveyId,
    String? farmerName,
    String? fatherName,
    String? gender,
    String? mobileNumber,
    String? aadhaarNumber,
    String? village,
    String? panchayat,
    String? block,
    String? district,
    String? state,
    double? landArea,
    String? landUnit,
    String? primaryCrop,
    double? latitude,
    double? longitude,
    String? photoLocalPath,
    String? photoUrl,
    String? photoStoragePath,
    String? remarks,
    String? status,
    String? syncStatus,
    bool? isDeleted,
    DateTime? deletedAt,
    String? deletedBy,
    int? syncAttempts,
    String? lastSyncError,
    String? createdBy,
    String? createdByName,
    String? createdByEmail,
    String? createdByRole,
    String? updatedBy,
    String? updatedByName,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? submittedAt,
    DateTime? lastSyncedAt,
  }) {
    return Survey(
      surveyId: surveyId ?? this.surveyId,
      farmerName: farmerName ?? this.farmerName,
      fatherName: fatherName ?? this.fatherName,
      gender: gender ?? this.gender,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      aadhaarNumber: aadhaarNumber ?? this.aadhaarNumber,
      village: village ?? this.village,
      panchayat: panchayat ?? this.panchayat,
      block: block ?? this.block,
      district: district ?? this.district,
      state: state ?? this.state,
      landArea: landArea ?? this.landArea,
      landUnit: landUnit ?? this.landUnit,
      primaryCrop: primaryCrop ?? this.primaryCrop,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      photoLocalPath: photoLocalPath ?? this.photoLocalPath,
      photoUrl: photoUrl ?? this.photoUrl,
      photoStoragePath: photoStoragePath ?? this.photoStoragePath,
      remarks: remarks ?? this.remarks,
      status: status ?? this.status,
      syncStatus: syncStatus ?? this.syncStatus,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      deletedBy: deletedBy ?? this.deletedBy,
      syncAttempts: syncAttempts ?? this.syncAttempts,
      lastSyncError: lastSyncError ?? this.lastSyncError,
      createdBy: createdBy ?? this.createdBy,
      createdByName: createdByName ?? this.createdByName,
      createdByEmail: createdByEmail ?? this.createdByEmail,
      createdByRole: createdByRole ?? this.createdByRole,
      updatedBy: updatedBy ?? this.updatedBy,
      updatedByName: updatedByName ?? this.updatedByName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      submittedAt: submittedAt ?? this.submittedAt,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }

  /// Converts this Survey to a Map suitable for SQLite storage.
  Map<String, dynamic> toMap() {
    return {
      'surveyId': surveyId,
      'farmerName': farmerName,
      'fatherName': fatherName,
      'gender': gender,
      'mobileNumber': mobileNumber,
      'aadhaarNumber': aadhaarNumber,
      'village': village,
      'panchayat': panchayat,
      'block': block,
      'district': district,
      'state': state,
      'landArea': landArea,
      'landUnit': landUnit,
      'primaryCrop': primaryCrop,
      'latitude': latitude,
      'longitude': longitude,
      'photoLocalPath': photoLocalPath,
      'photoUrl': photoUrl,
      'photoStoragePath': photoStoragePath,
      'remarks': remarks,
      'status': status,
      'syncStatus': syncStatus,
      'isDeleted': isDeleted ? 1 : 0,
      'deletedAt': deletedAt?.toIso8601String(),
      'deletedBy': deletedBy,
      'syncAttempts': syncAttempts,
      'lastSyncError': lastSyncError,
      'createdBy': createdBy,
      'createdByName': createdByName,
      'createdByEmail': createdByEmail,
      'createdByRole': createdByRole,
      'updatedBy': updatedBy,
      'updatedByName': updatedByName,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'submittedAt': submittedAt?.toIso8601String(),
      'lastSyncedAt': lastSyncedAt?.toIso8601String(),
    };
  }

  /// Creates a Survey from a SQLite Map.
  factory Survey.fromMap(Map<String, dynamic> map) {
    return Survey(
      surveyId: map['surveyId'] as String,
      farmerName: map['farmerName'] as String,
      fatherName: map['fatherName'] as String?,
      gender: map['gender'] as String,
      mobileNumber: map['mobileNumber'] as String,
      aadhaarNumber: map['aadhaarNumber'] as String?,
      village: map['village'] as String,
      panchayat: map['panchayat'] as String,
      block: map['block'] as String,
      district: map['district'] as String? ?? 'Pathankot',
      state: map['state'] as String? ?? 'Punjab',
      landArea: (map['landArea'] as num).toDouble(),
      landUnit: map['landUnit'] as String,
      primaryCrop: map['primaryCrop'] as String,
      latitude: map['latitude'] != null ? (map['latitude'] as num).toDouble() : null,
      longitude: map['longitude'] != null ? (map['longitude'] as num).toDouble() : null,
      photoLocalPath: map['photoLocalPath'] as String?,
      photoUrl: map['photoUrl'] as String?,
      photoStoragePath: map['photoStoragePath'] as String?,
      remarks: map['remarks'] as String?,
      status: map['status'] as String? ?? 'draft',
      syncStatus: map['syncStatus'] as String? ?? 'local',
      isDeleted: (map['isDeleted'] as int? ?? 0) == 1,
      deletedAt: map['deletedAt'] != null ? DateTime.parse(map['deletedAt'] as String) : null,
      deletedBy: map['deletedBy'] as String?,
      syncAttempts: map['syncAttempts'] as int? ?? 0,
      lastSyncError: map['lastSyncError'] as String?,
      createdBy: map['createdBy'] as String,
      createdByName: map['createdByName'] as String,
      createdByEmail: map['createdByEmail'] as String,
      createdByRole: map['createdByRole'] as String? ?? 'staff',
      updatedBy: map['updatedBy'] as String?,
      updatedByName: map['updatedByName'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      submittedAt: map['submittedAt'] != null ? DateTime.parse(map['submittedAt'] as String) : null,
      lastSyncedAt: map['lastSyncedAt'] != null ? DateTime.parse(map['lastSyncedAt'] as String) : null,
    );
  }

  /// Converts this Survey to a Map suitable for Firestore storage.
  /// Excludes local-only fields: photoLocalPath, syncStatus, syncAttempts, lastSyncError.
  Map<String, dynamic> toFirestore() {
    return {
      'surveyId': surveyId,
      'farmerName': farmerName,
      'fatherName': fatherName,
      'gender': gender,
      'mobileNumber': mobileNumber,
      'aadhaarNumber': aadhaarNumber,
      'village': village,
      'panchayat': panchayat,
      'block': block,
      'district': district,
      'state': state,
      'landArea': landArea,
      'landUnit': landUnit,
      'primaryCrop': primaryCrop,
      'latitude': latitude,
      'longitude': longitude,
      'photoUrl': photoUrl,
      'photoStoragePath': photoStoragePath,
      'remarks': remarks,
      'status': status,
      'isDeleted': isDeleted,
      'deletedAt': deletedAt != null ? Timestamp.fromDate(deletedAt!) : null,
      'deletedBy': deletedBy,
      'createdBy': createdBy,
      'createdByName': createdByName,
      'createdByEmail': createdByEmail,
      'createdByRole': createdByRole,
      'updatedBy': updatedBy,
      'updatedByName': updatedByName,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'submittedAt': submittedAt != null ? Timestamp.fromDate(submittedAt!) : null,
      'lastSyncedAt': lastSyncedAt != null ? Timestamp.fromDate(lastSyncedAt!) : null,
    };
  }

  /// Creates a Survey from Firestore document data.
  factory Survey.fromFirestore(Map<String, dynamic> data, String docId) {
    return Survey(
      surveyId: docId,
      farmerName: data['farmerName'] as String? ?? '',
      fatherName: data['fatherName'] as String?,
      gender: data['gender'] as String? ?? '',
      mobileNumber: data['mobileNumber'] as String? ?? '',
      aadhaarNumber: data['aadhaarNumber'] as String?,
      village: data['village'] as String? ?? '',
      panchayat: data['panchayat'] as String? ?? '',
      block: data['block'] as String? ?? '',
      district: data['district'] as String? ?? 'Pathankot',
      state: data['state'] as String? ?? 'Punjab',
      landArea: (data['landArea'] as num?)?.toDouble() ?? 0.0,
      landUnit: data['landUnit'] as String? ?? '',
      primaryCrop: data['primaryCrop'] as String? ?? '',
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      photoUrl: data['photoUrl'] as String?,
      photoStoragePath: data['photoStoragePath'] as String?,
      remarks: data['remarks'] as String?,
      status: data['status'] as String? ?? 'draft',
      syncStatus: 'synced',
      isDeleted: data['isDeleted'] as bool? ?? false,
      deletedAt: (data['deletedAt'] as Timestamp?)?.toDate(),
      deletedBy: data['deletedBy'] as String?,
      createdBy: data['createdBy'] as String? ?? '',
      createdByName: data['createdByName'] as String? ?? '',
      createdByEmail: data['createdByEmail'] as String? ?? '',
      createdByRole: data['createdByRole'] as String? ?? 'staff',
      updatedBy: data['updatedBy'] as String?,
      updatedByName: data['updatedByName'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      submittedAt: (data['submittedAt'] as Timestamp?)?.toDate(),
      lastSyncedAt: (data['lastSyncedAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Returns a masked Aadhaar number (e.g., 'XXXX XXXX 1234').
  /// Returns null if aadhaarNumber is null or empty.
  String? get maskedAadhaar {
    if (aadhaarNumber == null || aadhaarNumber!.isEmpty) return null;
    final digits = aadhaarNumber!.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 4) return null;
    final last4 = digits.substring(digits.length - 4);
    return 'XXXX XXXX $last4';
  }

  /// Returns true if all required fields are complete.
  bool get isComplete {
    return farmerName.isNotEmpty &&
        gender.isNotEmpty &&
        mobileNumber.isNotEmpty &&
        village.isNotEmpty &&
        panchayat.isNotEmpty &&
        block.isNotEmpty &&
        district.isNotEmpty &&
        state.isNotEmpty &&
        landArea > 0 &&
        landUnit.isNotEmpty &&
        primaryCrop.isNotEmpty &&
        latitude != null &&
        longitude != null &&
        (photoLocalPath != null && photoLocalPath!.isNotEmpty ||
            photoUrl != null && photoUrl!.isNotEmpty);
  }

  /// Returns true if the survey is in draft status.
  bool get isDraft => status == 'draft';

  /// Returns true if the survey has been submitted.
  bool get isSubmitted => status == 'submitted';
}

/// Typedef so the rest of the codebase can reference [SurveyModel].
typedef SurveyModel = Survey;
