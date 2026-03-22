import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/providers.dart';
import '../../data/services/member_service.dart';

class MemberPage extends ConsumerWidget {
  const MemberPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authService = ref.watch(authServiceProvider);
    final memberService = ref.watch(memberServiceProvider);
    final user = authService.currentUser;
    final isPro = user?.isPro ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('会员中心'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.paddingMd),
        children: [
          _buildCurrentTierCard(context, isPro, user),
          const SizedBox(height: AppSpacing.lg),
          _buildUsageCard(context, user, memberService),
          const SizedBox(height: AppSpacing.lg),
          _buildBenefitsCard(context, isPro),
          const SizedBox(height: AppSpacing.lg),
          if (!isPro) _buildUpgradeCard(context),
        ],
      ),
    );
  }

  Widget _buildCurrentTierCard(BuildContext context, bool isPro, dynamic user) {
    return Card(
      color: isPro ? AppColors.proTier : AppColors.freeTier,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.paddingLg),
        child: Column(
          children: [
            Icon(
              isPro ? Icons.workspace_premium : Icons.person,
              size: 64,
              color: Colors.white,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              isPro ? '专业版' : '免费版',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            if (user?.isOnTrial == true) ...[
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.paddingSm,
                  vertical: AppSpacing.paddingXs,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Text(
                  '试用中，剩余 ${_getTrialDaysLeft(user)} 天',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Text(
              isPro
                  ? '感谢您的支持'
                  : '升级专业版解锁更多功能',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsageCard(BuildContext context, dynamic user, MemberService memberService) {
    final storageUsed = user?.storageUsed ?? 0;
    final storageTotal = user?.storageTotal ?? 1073741824;
    final storagePercent = storageTotal > 0 ? storageUsed / storageTotal : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.paddingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '当前用量',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            _buildUsageRow(
              context,
              '存储空间',
              '${_formatBytes(storageUsed)} / ${_formatBytes(storageTotal)}',
              storagePercent,
            ),
            const Divider(),
            _buildUsageRow(
              context,
              '票据数量',
              '0 / 100',
              0.0,
            ),
            const Divider(),
            _buildUsageRow(
              context,
              '本月 OCR',
              '0 / 50 次',
              0.0,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBenefitsCard(BuildContext context, bool isPro) {
    final benefits = [
      _BenefitItem('存储空间', '1GB', '10GB', isPro),
      _BenefitItem('票据数量', '100 张', '无限', isPro),
      _BenefitItem('OCR 次数', '每月 50 次', '无限', isPro),
      _BenefitItem('导出原图', '不支持', '支持', isPro),
      _BenefitItem('多设备同步', '不支持', '支持', isPro),
      _BenefitItem('隐私箱', '不支持', '支持', isPro),
      _BenefitItem('主题皮肤', '不支持', '支持', isPro),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.paddingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '会员权益对比',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(1),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1),
              },
              children: [
                TableRow(
                  children: [
                    const SizedBox(),
                    Center(
                      child: Text(
                        '免费版',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isPro ? null : AppColors.primary,
                        ),
                      ),
                    ),
                    Center(
                      child: Text(
                        '专业版',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isPro ? AppColors.proTier : null,
                        ),
                      ),
                    ),
                  ],
                ),
                ...benefits.map(
                  (b) => TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(b.name),
                      ),
                      Center(child: Text(b.freeValue)),
                      Center(
                        child: Text(
                          b.proValue,
                          style: TextStyle(
                            color: b.isPro ? AppColors.proTier : null,
                            fontWeight: b.isPro ? FontWeight.bold : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpgradeCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.paddingLg),
        child: Column(
          children: [
            const Icon(
              Icons.workspace_premium,
              size: 48,
              color: AppColors.proTier,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '升级到专业版',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '解锁全部高级功能',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    child: const Text('月付'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.proTier,
                    ),
                    child: const Text('年付'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: () {},
              child: const Text('永久授权'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsageRow(BuildContext context, String label, String value, double percent) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          if (percent > 0)
            SizedBox(
              width: 100,
              child: LinearProgressIndicator(
                value: percent,
                backgroundColor: AppColors.borderLight,
              ),
            ),
          if (percent > 0) const SizedBox(width: AppSpacing.sm),
          Text(value),
        ],
      ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  int _getTrialDaysLeft(dynamic user) {
    if (user?.trialExpiresAt == null) return 0;
    return user.trialExpiresAt.difference(DateTime.now()).inDays;
  }
}

class _BenefitItem {
  final String name;
  final String freeValue;
  final String proValue;
  final bool isPro;

  _BenefitItem(this.name, this.freeValue, this.proValue, this.isPro);
}
