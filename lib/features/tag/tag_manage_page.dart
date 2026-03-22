import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/providers.dart';
import '../../data/models/tag_model.dart';
import '../../shared/widgets/empty_state_widget.dart';

class TagManagePage extends ConsumerStatefulWidget {
  const TagManagePage({super.key});

  @override
  ConsumerState<TagManagePage> createState() => _TagManagePageState();
}

class _TagManagePageState extends ConsumerState<TagManagePage> {
  List<dynamic> _tags = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTags();
  }

  Future<void> _loadTags() async {
    final authService = ref.read(authServiceProvider);
    final user = authService.currentUser;
    if (user == null) return;

    try {
      final tagRepo = ref.read(tagRepositoryProvider);
      final tags = await tagRepo.getTagList(user.id);
      setState(() {
        _tags = tags;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('标签管理'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddTagDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tags.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.label_outline,
                  title: '暂无标签',
                  message: '点击右上角按钮创建标签',
                )
              : ListView.builder(
                  itemCount: _tags.length,
                  itemBuilder: (context, index) {
                    final tag = _tags[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        child: const Icon(Icons.label),
                      ),
                      title: Text(tag.name),
                      subtitle: Text('${tag.usageCount} 个票据'),
                      trailing: PopupMenuButton(
                        itemBuilder: (context) => [
                          const PopupMenuItem(value: 'edit', child: Text('编辑')),
                          const PopupMenuItem(value: 'merge', child: Text('合并')),
                          const PopupMenuItem(value: 'delete', child: Text('删除')),
                        ],
                        onSelected: (value) {
                          if (value == 'edit') {
                            _showEditTagDialog(tag);
                          } else if (value == 'delete') {
                            _deleteTag(tag);
                          }
                        },
                      ),
                    );
                  },
                ),
    );
  }

  void _showAddTagDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('新建标签'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: '标签名称',
            hintText: '请输入标签名称',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) return;
              final authService = ref.read(authServiceProvider);
              final user = authService.currentUser;
              if (user == null) return;

              final tagRepo = ref.read(tagRepositoryProvider);
              final newTag = TagModel(
                id: const Uuid().v4(),
                name: controller.text.trim(),
                userId: user.id,
              );
              await tagRepo.createTag(newTag);
              if (context.mounted) {
                Navigator.pop(context);
                _loadTags();
              }
            },
            child: const Text('创建'),
          ),
        ],
      ),
    );
  }

  void _showEditTagDialog(dynamic tag) {
    final controller = TextEditingController(text: tag.name);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('编辑标签'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: '标签名称',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) return;
              final tagRepo = ref.read(tagRepositoryProvider);
              await tagRepo.updateTag(tag.copyWith(name: controller.text.trim()));
              if (context.mounted) {
                Navigator.pop(context);
                _loadTags();
              }
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteTag(dynamic tag) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除标签'),
        content: Text('确定要删除标签"${tag.name}"吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final tagRepo = ref.read(tagRepositoryProvider);
      await tagRepo.deleteTag(tag.id);
      _loadTags();
    }
  }
}
