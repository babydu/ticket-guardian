import 'package:flutter/material.dart';
import '../../core/constants/app_spacing.dart';

class HelpFeedbackPage extends StatelessWidget {
  const HelpFeedbackPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('帮助与反馈'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.paddingMd),
        children: [
          _buildSection(
            context,
            title: '常见问题',
            children: [
              ExpansionTile(
                title: const Text('如何添加票据？'),
                children: const [
                  Padding(
                    padding: EdgeInsets.all(AppSpacing.paddingMd),
                    child: Text(
                      '点击首页的"拍照"或"从相册选择"按钮，选择图片后即可创建票据。',
                    ),
                  ),
                ],
              ),
              ExpansionTile(
                title: const Text('如何进行 OCR 识别？'),
                children: const [
                  Padding(
                    padding: EdgeInsets.all(AppSpacing.paddingMd),
                    child: Text(
                      '在票据编辑页面，点击"识别文字"按钮即可进行 OCR 识别。默认使用本地识别，保护您的隐私。',
                    ),
                  ),
                ],
              ),
              ExpansionTile(
                title: const Text('如何创建合集和标签？'),
                children: const [
                  Padding(
                    padding: EdgeInsets.all(AppSpacing.paddingMd),
                    child: Text(
                      '通过右上角菜单进入"合集管理"或"标签管理"页面，可以创建、编辑和删除合集和标签。',
                    ),
                  ),
                ],
              ),
              ExpansionTile(
                title: const Text('如何备份数据？'),
                children: const [
                  Padding(
                    padding: EdgeInsets.all(AppSpacing.paddingMd),
                    child: Text(
                      '在"数据备份与恢复"页面，可以设置云端备份或手动导出数据。',
                    ),
                  ),
                ],
              ),
              ExpansionTile(
                title: const Text('私密票据如何使用？'),
                children: const [
                  Padding(
                    padding: EdgeInsets.all(AppSpacing.paddingMd),
                    child: Text(
                      '在编辑票据时，开启"私密"开关即可将票据设为私密。私密票据需要验证密码或生物识别才能查看。',
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _buildSection(
            context,
            title: '意见反馈',
            children: [
              ListTile(
                leading: const Icon(Icons.feedback_outlined),
                title: const Text('提交反馈'),
                subtitle: const Text('遇到问题或有改进建议？'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('反馈功能开发中')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.star_outline),
                title: const Text('给我们评分'),
                subtitle: const Text('您的支持是我们前进的动力'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('感谢您的支持')),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _buildSection(
            context,
            title: '联系我们',
            children: [
              const ListTile(
                leading: Icon(Icons.email_outlined),
                title: Text('邮箱'),
                subtitle: Text('support@ticketkeeper.com'),
              ),
              ListTile(
                leading: const Icon(Icons.help_center_outlined),
                title: const Text('帮助中心'),
                subtitle: const Text('查看更多帮助内容'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
            ],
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
