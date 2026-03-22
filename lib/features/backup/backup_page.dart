import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/providers.dart';
import '../../data/services/backup_service.dart';

class BackupPage extends ConsumerStatefulWidget {
  const BackupPage({super.key});

  @override
  ConsumerState<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends ConsumerState<BackupPage> {
  bool _autoBackupEnabled = false;
  String _backupFrequency = 'daily';
  bool _isExporting = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('数据备份与恢复'),
      ),
      body: _isExporting
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    '正在导出数据...',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '请耐心等待',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.paddingMd),
              children: [
                _buildCloudBackupSection(),
                const SizedBox(height: AppSpacing.md),
                _buildAutoBackupSection(),
                const SizedBox(height: AppSpacing.md),
                _buildManualBackupSection(),
                const SizedBox(height: AppSpacing.lg),
                _buildStorageInfo(),
                const SizedBox(height: AppSpacing.lg),
                _buildProTip(),
              ],
            ),
    );
  }

  Widget _buildCloudBackupSection() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.paddingMd,
              AppSpacing.paddingMd,
              AppSpacing.paddingMd,
              AppSpacing.paddingSm,
            ),
            child: Text(
              '云端备份',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          SwitchListTile(
            title: const Text('启用云端备份'),
            subtitle: const Text('将数据同步到云端存储'),
            value: false,
            onChanged: (value) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('云端备份功能开发中')),
              );
            },
          ),
          ListTile(
            title: const Text('云端存储服务'),
            subtitle: const Text('WebDAV / 阿里云 OSS'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _showCloudStorageDialog,
          ),
          ListTile(
            title: const Text('备份范围'),
            subtitle: const Text('元数据 + 缩略图'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _showBackupScopeDialog,
          ),
        ],
      ),
    );
  }

  Widget _buildAutoBackupSection() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.paddingMd,
              AppSpacing.paddingMd,
              AppSpacing.paddingMd,
              AppSpacing.paddingSm,
            ),
            child: Text(
              '自动备份',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          SwitchListTile(
            title: const Text('启用自动备份'),
            subtitle: const Text('按设定频率自动备份到本地'),
            value: _autoBackupEnabled,
            onChanged: (value) {
              setState(() => _autoBackupEnabled = value);
            },
          ),
          if (_autoBackupEnabled)
            ListTile(
              title: const Text('备份频率'),
              subtitle: Text(_backupFrequency == 'daily' ? '每日' : '每周'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _showFrequencyDialog,
            ),
        ],
      ),
    );
  }

  Widget _buildManualBackupSection() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.paddingMd,
              AppSpacing.paddingMd,
              AppSpacing.paddingMd,
              AppSpacing.paddingSm,
            ),
            child: Text(
              '手动备份',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.upload),
            title: const Text('导出数据'),
            subtitle: const Text('将数据导出为压缩包'),
            onTap: _exportData,
          ),
          ListTile(
            leading: const Icon(Icons.download),
            title: const Text('导入数据'),
            subtitle: const Text('从备份文件恢复数据'),
            onTap: _importData,
          ),
        ],
      ),
    );
  }

  Widget _buildStorageInfo() {
    final authService = ref.watch(authServiceProvider);
    final user = authService.currentUser;

    if (user == null) return const SizedBox();

    final storageUsed = user.storageUsed;
    final storageTotal = user.storageTotal;
    final percent = storageTotal > 0 ? storageUsed / storageTotal : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.paddingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '存储空间',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '${_formatBytes(storageUsed)} / ${_formatBytes(storageTotal)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            LinearProgressIndicator(
              value: percent,
              backgroundColor: AppColors.borderLight,
              valueColor: AlwaysStoppedAnimation<Color>(
                percent > 0.9 ? AppColors.error : AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProTip() {
    return Card(
      color: AppColors.info.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.paddingMd),
        child: Row(
          children: [
            const Icon(Icons.lightbulb_outline, color: AppColors.info),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '专业版特权',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppColors.info,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '升级专业版可享受：无限云端存储空间，原图完整备份，多设备同步、隐私箱保护。',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportData() async {
    final result = await showDialog<ExportOptions>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('导出数据'),
        content: const Text('确定要导出所有数据吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, const ExportOptions()),
            child: const Text('开始导出'),
          ),
        ],
      ),
    );

    if (result == null) return;

    setState(() => _isExporting = true);

    try {
      final backupService = ref.read(backupServiceProvider);
      final zipPath = await backupService.exportData(result);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('导出成功: $zipPath')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('导出失败: $e')),
        );
      }
    } finally {
      setState(() => _isExporting = false);
    }
  }

  Future<void> _importData() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('导入功能开发中')),
    );
  }

  void _showCloudStorageDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('云端存储服务'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.cloud),
              title: const Text('WebDAV'),
              subtitle: const Text('自建服务器'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('WebDAV 配置开发中')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.cloud_queue),
              title: const Text('阿里云 OSS'),
              subtitle: const Text('阿里云对象存储'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('阿里云 OSS 配置开发中')),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  void _showBackupScopeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('备份范围'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text('仅元数据'),
              subtitle: Text('不包含图片'),
            ),
            const ListTile(
              title: Text('元数据 + 缩略图'),
              subtitle: Text('适合快速备份'),
            ),
            ListTile(
              title: const Text('完整数据'),
              subtitle: const Text('包含原图（专业版）'),
              enabled: false,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('关闭')),
        ],
      ),
    );
  }

  void _showFrequencyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('备份频率'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('每日'),
              subtitle: const Text('每天自动备份一次'),
              value: 'daily',
              groupValue: _backupFrequency,
              onChanged: (value) {
                setState(() => _backupFrequency = value!);
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('每周'),
              subtitle: const Text('每周自动备份一次'),
              value: 'weekly',
              groupValue: _backupFrequency,
              onChanged: (value) {
                setState(() => _backupFrequency = value!);
                Navigator.pop(context);
              },
            ),
          ],
        ),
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
}
