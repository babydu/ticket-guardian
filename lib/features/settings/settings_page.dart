import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authService = ref.watch(authServiceProvider);
    final user = authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.paddingMd),
        children: [
          _buildSection(
            context,
            title: '偏好设置',
            children: [
              ListTile(
                leading: const Icon(Icons.dark_mode),
                title: const Text('主题'),
                subtitle: Text(_getThemeText(user?.theme ?? 'system')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showThemeDialog(context, ref),
              ),
              ListTile(
                leading: const Icon(Icons.text_fields),
                title: const Text('OCR 模式'),
                subtitle: Text(user?.ocrMode == 'cloud_first' ? '云端优先' : '本地优先'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showOcrModeDialog(context, ref),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.cloud),
                title: const Text('云端备份'),
                subtitle: const Text('启用后自动同步数据'),
                value: user?.cloudBackupEnabled ?? false,
                onChanged: (value) {
                  authService.updateCloudBackup(value);
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _buildSection(
            context,
            title: '关于',
            children: [
              ListTile(
                leading: const Icon(Icons.privacy_tip),
                title: const Text('隐私政策'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.description),
                title: const Text('用户协议'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.info),
                title: const Text('版本信息'),
                subtitle: const Text('1.0.0'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getThemeText(String theme) {
    switch (theme) {
      case 'light':
        return '浅色';
      case 'dark':
        return '深色';
      default:
        return '跟随系统';
    }
  }

  void _showThemeDialog(BuildContext context, WidgetRef ref) {
    final authService = ref.read(authServiceProvider);

    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('选择主题'),
        children: [
          RadioListTile<String>(
            title: const Text('跟随系统'),
            value: 'system',
            groupValue: authService.currentUser?.theme ?? 'system',
            onChanged: (value) {
              authService.updateTheme(value!);
              Navigator.pop(context);
            },
          ),
          RadioListTile<String>(
            title: const Text('浅色'),
            value: 'light',
            groupValue: authService.currentUser?.theme ?? 'system',
            onChanged: (value) {
              authService.updateTheme(value!);
              Navigator.pop(context);
            },
          ),
          RadioListTile<String>(
            title: const Text('深色'),
            value: 'dark',
            groupValue: authService.currentUser?.theme ?? 'system',
            onChanged: (value) {
              authService.updateTheme(value!);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  void _showOcrModeDialog(BuildContext context, WidgetRef ref) {
    final authService = ref.read(authServiceProvider);

    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('OCR 识别模式'),
        children: [
          RadioListTile<String>(
            title: const Text('本地优先（推荐）'),
            subtitle: const Text('隐私保护，离线可用'),
            value: 'local_first',
            groupValue: authService.currentUser?.ocrMode ?? 'local_first',
            onChanged: (value) {
              authService.updateOcrMode(value!);
              Navigator.pop(context);
            },
          ),
          RadioListTile<String>(
            title: const Text('云端优先'),
            subtitle: const Text('识别精度更高，需联网'),
            value: 'cloud_first',
            groupValue: authService.currentUser?.ocrMode ?? 'local_first',
            onChanged: (value) {
              authService.updateOcrMode(value!);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, {required String title, required List<Widget> children}) {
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
