import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';

class BackupPage extends ConsumerStatefulWidget {
  const BackupPage({super.key});

  @override
  ConsumerState<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends ConsumerState<BackupPage> {
  bool _autoBackupEnabled = false;
  String _backupFrequency = 'daily';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('数据备份与恢复'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.paddingMd),
        children: [
          _buildSection(
            title: '云端备份',
            children: [
              SwitchListTile(
                title: const Text('启用云端备份'),
                subtitle: const Text('将数据同步到云端存储'),
                value: false,
                onChanged: (value) {},
              ),
              ListTile(
                title: const Text('云端存储服务'),
                subtitle: const Text('未配置'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
              ListTile(
                title: const Text('备份范围'),
                subtitle: const Text('元数据 + 缩略图'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _buildSection(
            title: '自动备份',
            children: [
              SwitchListTile(
                title: const Text('启用自动备份'),
                subtitle: const Text('按设定频率自动备份'),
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
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => SimpleDialog(
                        title: const Text('备份频率'),
                        children: [
                          RadioListTile<String>(
                            title: const Text('每日'),
                            value: 'daily',
                            groupValue: _backupFrequency,
                            onChanged: (value) {
                              setState(() => _backupFrequency = value!);
                              Navigator.pop(context);
                            },
                          ),
                          RadioListTile<String>(
                            title: const Text('每周'),
                            value: 'weekly',
                            groupValue: _backupFrequency,
                            onChanged: (value) {
                              setState(() => _backupFrequency = value!);
                              Navigator.pop(context);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _buildSection(
            title: '手动备份',
            children: [
              ListTile(
                leading: const Icon(Icons.upload),
                title: const Text('导出数据'),
                subtitle: const Text('将数据导出为压缩包'),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('导出功能开发中')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.download),
                title: const Text('导入数据'),
                subtitle: const Text('从备份文件恢复数据'),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('导入功能开发中')),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Card(
            color: AppColors.info.withValues(alpha: 0.1),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.paddingMd),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppColors.info),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      '免费用户仅支持导出元数据和缩略图，专业版用户支持完整数据导出。',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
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
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}
