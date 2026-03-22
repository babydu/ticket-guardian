import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/providers.dart';
import '../../data/services/privacy_box_service.dart';
import '../../data/services/theme_skin_service.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    final authService = ref.watch(authServiceProvider);
    final memberService = ref.watch(memberServiceProvider);
    final themeService = ref.watch(themeSkinServiceProvider);
    final user = authService.currentUser;
    final isPro = user?.isPro ?? false;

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
                title: const Text('主题模式'),
                subtitle: Text(_getThemeText(user?.theme ?? 'system')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showThemeDialog(context, ref),
              ),
              ListTile(
                leading: const Icon(Icons.palette),
                title: const Text('主题皮肤'),
                subtitle: Text(isPro ? '经典蓝' : '升级专业版解锁'),
                trailing: const Icon(Icons.chevron_right),
                onTap: isPro ? () => _showThemeSkinDialog(context, ref) : null,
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
            title: '隐私安全',
            children: [
              ListTile(
                leading: const Icon(Icons.lock),
                title: const Text('隐私箱'),
                subtitle: Text(isPro ? '保护您的私密票据' : '升级专业版解锁'),
                trailing: const Icon(Icons.chevron_right),
                onTap: isPro ? () => _showPrivacyBoxDialog(context, ref) : null,
              ),
              if (isPro)
                SwitchListTile(
                  secondary: const Icon(Icons.screenshot),
                  title: const Text('防截屏保护'),
                  subtitle: const Text('在相册预览时模糊处理图片'),
                  value: false,
                  onChanged: (value) {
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
      builder: (context) => AlertDialog(
        title: const Text('选择主题'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
        ),
      ),
    );
  }

  void _showOcrModeDialog(BuildContext context, WidgetRef ref) {
    final authService = ref.read(authServiceProvider);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('OCR 识别模式'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
        ),
      ),
    );
  }

  void _showThemeSkinDialog(BuildContext context, WidgetRef ref) {
    final themeService = ref.read(themeSkinServiceProvider);
    final presets = themeService.availablePresets;

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppSpacing.paddingMd),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '选择主题皮肤',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: presets.map((preset) {
                final isSelected = themeService.currentPreset.id == preset.id;
                return GestureDetector(
                  onTap: () {
                    themeService.setPreset(preset.id);
                    Navigator.pop(context);
                    setState(() {});
                  },
                  child: Container(
                    width: 80,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.borderLight,
                        width: isSelected ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: preset.primaryColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          preset.name,
                          style: const TextStyle(fontSize: 12),
                          textAlign: TextAlign.center,
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check_circle,
                            color: AppColors.primary,
                            size: 16,
                          ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  void _showPrivacyBoxDialog(BuildContext context, WidgetRef ref) {
    final privacyService = ref.read(privacyBoxServiceProvider);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('隐私箱设置'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.lock),
              title: const Text('设置密码'),
              onTap: () async {
                Navigator.pop(context);
                final password = await _showSetPasswordDialog(context);
                if (password != null) {
                  await privacyService.enable(password);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('隐私箱密码已设置')),
                    );
                  }
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.lock_open),
              title: const Text('关闭隐私箱'),
              onTap: () async {
                Navigator.pop(context);
                await privacyService.disable();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('隐私箱已关闭')),
                  );
                }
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

  Future<String?> _showSetPasswordDialog(BuildContext context) async {
    final controller = TextEditingController();
    final confirmController = TextEditingController();

    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('设置隐私箱密码'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: '输入密码',
                hintText: '至少 6 位',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: confirmController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: '确认密码',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.length < 6) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('密码长度至少为 6 位')),
                );
                return;
              }
              if (controller.text != confirmController.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('两次输入的密码不一致')),
                );
                return;
              }
              Navigator.pop(context, controller.text);
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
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
