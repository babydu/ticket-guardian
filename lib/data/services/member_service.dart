import '../models/user_model.dart';

class MemberTier {
  final int storageLimit;
  final int ticketLimit;
  final int ocrLimitPerMonth;
  final bool canExportOriginal;
  final bool canMultiDevice;
  final bool canPrivacyBox;
  final bool canThemeSkin;

  const MemberTier({
    required this.storageLimit,
    required this.ticketLimit,
    required this.ocrLimitPerMonth,
    required this.canExportOriginal,
    required this.canMultiDevice,
    required this.canPrivacyBox,
    required this.canThemeSkin,
  });
}

class MemberBenefits {
  static const freeTier = MemberTier(
    storageLimit: 1073741824,
    ticketLimit: 100,
    ocrLimitPerMonth: 50,
    canExportOriginal: false,
    canMultiDevice: false,
    canPrivacyBox: false,
    canThemeSkin: false,
  );

  static const proTier = MemberTier(
    storageLimit: 10737418240,
    ticketLimit: -1,
    ocrLimitPerMonth: -1,
    canExportOriginal: true,
    canMultiDevice: true,
    canPrivacyBox: true,
    canThemeSkin: true,
  );

  static MemberTier getTier(String memberLevel) {
    return memberLevel == 'pro' ? proTier : freeTier;
  }
}

class MemberService {
  int _monthlyOcrUsed = 0;
  DateTime? _lastResetTime;

  void recordOcrUsage() {
    _monthlyOcrUsed++;
  }

  int get monthlyOcrRemaining {
    _checkAndResetMonthly();
    return MemberBenefits.freeTier.ocrLimitPerMonth - _monthlyOcrUsed;
  }

  bool checkStorageQuota(UserModel user) {
    final tier = MemberBenefits.getTier(user.memberLevel);
    return user.storageUsed < tier.storageLimit;
  }

  bool checkTicketQuota(UserModel user, int currentCount) {
    final tier = MemberBenefits.getTier(user.memberLevel);
    if (tier.ticketLimit == -1) return true;
    return currentCount < tier.ticketLimit;
  }

  bool checkOcrQuota() {
    _checkAndResetMonthly();
    return _monthlyOcrUsed < MemberBenefits.freeTier.ocrLimitPerMonth;
  }

  bool canExportOriginal(UserModel user) {
    if (user.isPro) return true;
    final trialTier = user.trialExpiresAt;
    if (trialTier != null && trialTier.isAfter(DateTime.now())) {
      return true;
    }
    return MemberBenefits.freeTier.canExportOriginal;
  }

  bool canUsePrivacyBox(UserModel user) {
    if (user.isPro) return true;
    final trialTier = user.trialExpiresAt;
    if (trialTier != null && trialTier.isAfter(DateTime.now())) {
      return true;
    }
    return MemberBenefits.freeTier.canPrivacyBox;
  }

  bool canUseThemeSkin(UserModel user) {
    if (user.isPro) return true;
    final trialTier = user.trialExpiresAt;
    if (trialTier != null && trialTier.isAfter(DateTime.now())) {
      return true;
    }
    return MemberBenefits.freeTier.canThemeSkin;
  }

  void _checkAndResetMonthly() {
    final now = DateTime.now();
    if (_lastResetTime == null ||
        now.month != _lastResetTime!.month ||
        now.year != _lastResetTime!.year) {
      _monthlyOcrUsed = 0;
      _lastResetTime = now;
    }
  }

  String formatStorageLimit(UserModel user) {
    final tier = MemberBenefits.getTier(user.memberLevel);
    final used = _formatBytes(user.storageUsed);
    final total = _formatBytes(tier.storageLimit);
    return '$used / $total';
  }

  double storageUsagePercent(UserModel user) {
    final tier = MemberBenefits.getTier(user.memberLevel);
    if (tier.storageLimit == 0) return 0;
    return user.storageUsed / tier.storageLimit;
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  void resetMonthlyUsage() {
    _monthlyOcrUsed = 0;
    _lastResetTime = DateTime.now();
  }
}
