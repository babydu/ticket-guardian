class UserModel {
  final String id;
  final String phoneNumber;
  final String memberLevel;
  final int storageUsed;
  final int storageTotal;
  final String ocrMode;
  final bool cloudBackupEnabled;
  final String theme;
  final DateTime createdAt;
  final DateTime? trialExpiresAt;

  const UserModel({
    required this.id,
    required this.phoneNumber,
    this.memberLevel = 'free',
    this.storageUsed = 0,
    this.storageTotal = 1073741824,
    this.ocrMode = 'local_first',
    this.cloudBackupEnabled = false,
    this.theme = 'system',
    required this.createdAt,
    this.trialExpiresAt,
  });

  bool get isPro {
    if (memberLevel == 'pro') return true;
    if (trialExpiresAt != null && trialExpiresAt!.isAfter(DateTime.now())) return true;
    return false;
  }

  bool get isOnTrial {
    if (memberLevel == 'free' && trialExpiresAt != null) {
      return trialExpiresAt!.isAfter(DateTime.now());
    }
    return false;
  }

  double get storageUsagePercent {
    if (storageTotal == 0) return 0;
    return storageUsed / storageTotal;
  }

  String get formattedStorageUsed {
    return _formatBytes(storageUsed);
  }

  String get formattedStorageTotal {
    return _formatBytes(storageTotal);
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  UserModel copyWith({
    String? id,
    String? phoneNumber,
    String? memberLevel,
    int? storageUsed,
    int? storageTotal,
    String? ocrMode,
    bool? cloudBackupEnabled,
    String? theme,
    DateTime? createdAt,
    DateTime? trialExpiresAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      memberLevel: memberLevel ?? this.memberLevel,
      storageUsed: storageUsed ?? this.storageUsed,
      storageTotal: storageTotal ?? this.storageTotal,
      ocrMode: ocrMode ?? this.ocrMode,
      cloudBackupEnabled: cloudBackupEnabled ?? this.cloudBackupEnabled,
      theme: theme ?? this.theme,
      createdAt: createdAt ?? this.createdAt,
      trialExpiresAt: trialExpiresAt ?? this.trialExpiresAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'phone_number': phoneNumber,
      'member_level': memberLevel,
      'storage_used': storageUsed,
      'storage_total': storageTotal,
      'ocr_mode': ocrMode,
      'cloud_backup_enabled': cloudBackupEnabled ? 1 : 0,
      'theme': theme,
      'created_at': createdAt.millisecondsSinceEpoch,
      'trial_expires_at': trialExpiresAt?.millisecondsSinceEpoch,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      phoneNumber: map['phone_number'] as String,
      memberLevel: map['member_level'] as String? ?? 'free',
      storageUsed: map['storage_used'] as int? ?? 0,
      storageTotal: map['storage_total'] as int? ?? 1073741824,
      ocrMode: map['ocr_mode'] as String? ?? 'local_first',
      cloudBackupEnabled: (map['cloud_backup_enabled'] as int? ?? 0) == 1,
      theme: map['theme'] as String? ?? 'system',
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      trialExpiresAt: map['trial_expires_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['trial_expires_at'] as int)
          : null,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
