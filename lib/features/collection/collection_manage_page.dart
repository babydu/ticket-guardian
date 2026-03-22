import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/providers.dart';
import '../../data/models/collection_model.dart';
import '../../shared/widgets/empty_state_widget.dart';

class CollectionManagePage extends ConsumerStatefulWidget {
  const CollectionManagePage({super.key});

  @override
  ConsumerState<CollectionManagePage> createState() => _CollectionManagePageState();
}

class _CollectionManagePageState extends ConsumerState<CollectionManagePage> {
  List<CollectionModel> _collections = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCollections();
  }

  Future<void> _loadCollections() async {
    final authService = ref.read(authServiceProvider);
    final user = authService.currentUser;
    if (user == null) return;

    try {
      final collectionRepo = ref.read(collectionRepositoryProvider);
      final collections = await collectionRepo.getCollectionList(user.id);
      setState(() {
        _collections = collections;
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
        title: const Text('合集管理'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _collections.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.folder_outlined,
                  title: '暂无合集',
                  message: '点击右上角按钮创建合集',
                )
              : ListView.builder(
                  itemCount: _collections.length,
                  itemBuilder: (context, index) {
                    final collection = _collections[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        child: const Icon(Icons.folder),
                      ),
                      title: Text(collection.name),
                      subtitle: Text('${collection.ticketCount} 个票据'),
                      trailing: PopupMenuButton(
                        itemBuilder: (context) => [
                          const PopupMenuItem(value: 'edit', child: Text('编辑')),
                          const PopupMenuItem(value: 'delete', child: Text('删除')),
                        ],
                        onSelected: (value) {
                          if (value == 'edit') {
                            _showEditDialog(collection);
                          } else if (value == 'delete') {
                            _deleteCollection(collection);
                          }
                        },
                      ),
                    );
                  },
                ),
    );
  }

  void _showAddDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('新建合集'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: '合集名称',
            hintText: '请输入合集名称',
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

              final collectionRepo = ref.read(collectionRepositoryProvider);
              final collection = CollectionModel(
                id: const Uuid().v4(),
                name: controller.text.trim(),
                userId: user.id,
                createTime: DateTime.now(),
              );
              await collectionRepo.createCollection(collection);
              if (context.mounted) {
                Navigator.pop(context);
                _loadCollections();
              }
            },
            child: const Text('创建'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(CollectionModel collection) {
    final controller = TextEditingController(text: collection.name);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('编辑合集'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: '合集名称',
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
              final collectionRepo = ref.read(collectionRepositoryProvider);
              await collectionRepo.updateCollection(
                collection.copyWith(name: controller.text.trim()),
              );
              if (context.mounted) {
                Navigator.pop(context);
                _loadCollections();
              }
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteCollection(CollectionModel collection) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除合集'),
        content: Text('确定要删除合集"${collection.name}"吗？票据不会被删除。'),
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
      final collectionRepo = ref.read(collectionRepositoryProvider);
      await collectionRepo.deleteCollection(collection.id);
      _loadCollections();
    }
  }
}
