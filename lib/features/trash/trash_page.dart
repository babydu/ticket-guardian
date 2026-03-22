import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_spacing.dart';
import '../../shared/widgets/empty_state_widget.dart';

class TrashPage extends ConsumerStatefulWidget {
  const TrashPage({super.key});

  @override
  ConsumerState<TrashPage> createState() => _TrashPageState();
}

class _TrashPageState extends ConsumerState<TrashPage> {
  List<dynamic> _trashItems = [];
  bool _isLoading = true;
  final Set<String> _selectedIds = {};
  bool _isMultiSelectMode = false;

  @override
  void initState() {
    super.initState();
    _loadTrashItems();
  }

  Future<void> _loadTrashItems() async {
    setState(() => _isLoading = false);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isMultiSelectMode ? '已选择 ${_selectedIds.length} 项' : '回收站'),
        actions: [
          if (_isMultiSelectMode)
            TextButton(
              onPressed: () {
                setState(() {
                  _isMultiSelectMode = false;
                  _selectedIds.clear();
                });
              },
              child: const Text('取消'),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _trashItems.isEmpty
              ? const EmptyStateWidget(
                  icon: Icons.delete_outline,
                  title: '回收站为空',
                  message: '删除的票据将在此保留 30 天',
                )
              : ListView.builder(
                  itemCount: _trashItems.length,
                  itemBuilder: (context, index) {
                    final item = _trashItems[index];
                    return ListTile(
                      leading: _isMultiSelectMode
                          ? Checkbox(
                              value: _selectedIds.contains(item.id),
                              onChanged: (value) {
                                setState(() {
                                  if (value == true) {
                                    _selectedIds.add(item.id);
                                  } else {
                                    _selectedIds.remove(item.id);
                                  }
                                });
                              },
                            )
                          : const CircleAvatar(
                              backgroundColor: Colors.grey,
                              child: Icon(Icons.receipt, color: Colors.white),
                            ),
                      title: Text(item.ticketData['title'] ?? '未知票据'),
                      subtitle: Text(
                        '剩余 ${item.daysUntilPermanentDelete} 天',
                      ),
                      onLongPress: () {
                        setState(() {
                          _isMultiSelectMode = true;
                          _selectedIds.add(item.id);
                        });
                      },
                    );
                  },
                ),
      bottomNavigationBar: _isMultiSelectMode && _selectedIds.isNotEmpty
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.paddingMd),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _restoreSelected,
                        icon: const Icon(Icons.restore),
                        label: const Text('恢复'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _permanentDeleteSelected,
                        icon: const Icon(Icons.delete_forever),
                        label: const Text('彻底删除'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Future<void> _restoreSelected() async {
    setState(() => _isMultiSelectMode = false);
    _selectedIds.clear();
    await _loadTrashItems();
  }

  Future<void> _permanentDeleteSelected() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('彻底删除'),
        content: Text('确定要彻底删除 ${_selectedIds.length} 个票据吗？此操作不可恢复。'),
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
      setState(() {
        _isMultiSelectMode = false;
        _selectedIds.clear();
      });
      await _loadTrashItems();
    }
  }
}
