import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/providers.dart';
import '../../shared/widgets/empty_state_widget.dart';

class TrashPage extends ConsumerStatefulWidget {
  const TrashPage({super.key});

  @override
  ConsumerState<TrashPage> createState() => _TrashPageState();
}

class _TrashPageState extends ConsumerState<TrashPage> {
  List<TrashItem> _trashItems = [];
  bool _isLoading = true;
  final Set<String> _selectedIds = {};
  bool _isMultiSelectMode = false;

  @override
  void initState() {
    super.initState();
    _loadTrashItems();
  }

  Future<void> _loadTrashItems() async {
    setState(() => _isLoading = true);

    try {
      final dbHelper = ref.read(databaseHelperProvider);
      final db = await dbHelper.database;
      final results = await db.query(
        'trash_items',
        orderBy: 'delete_time DESC',
      );

      final items = <TrashItem>[];
      for (final row in results) {
        final deleteTime = DateTime.fromMillisecondsSinceEpoch(
          row['delete_time'] as int,
        );
        final ticketSnapshot = row['ticket_snapshot'] as String;
        Map<String, dynamic>? ticketData;
        try {
          ticketData = json.decode(ticketSnapshot) as Map<String, dynamic>;
        } catch (_) {
          ticketData = {'title': '未知票据'};
        }

        items.add(TrashItem(
          id: row['id'] as String,
          ticketId: row['ticket_id'] as String,
          deleteTime: deleteTime,
          ticketData: ticketData,
        ));
      }

      setState(() {
        _trashItems = items;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _restoreItem(String id) async {
    try {
      final dbHelper = ref.read(databaseHelperProvider);
      final db = await dbHelper.database;

      final result = await db.query(
        'trash_items',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (result.isEmpty) return;

      final ticketSnapshot = result.first['ticket_snapshot'] as String;
      final ticketData = json.decode(ticketSnapshot) as Map<String, dynamic>;

      ticketData.remove('images');
      ticketData.remove('tags');

      await db.insert('tickets', ticketData);
      await db.delete('trash_items', where: 'id = ?', whereArgs: [id]);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('已恢复')),
        );
        _loadTrashItems();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('恢复失败: $e')),
        );
      }
    }
  }

  Future<void> _permanentDeleteItem(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('彻底删除'),
        content: const Text('确定要彻底删除此票据吗？此操作不可恢复。'),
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

    if (confirmed != true) return;

    try {
      final dbHelper = ref.read(databaseHelperProvider);
      final db = await dbHelper.database;
      await db.delete('trash_items', where: 'id = ?', whereArgs: [id]);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('已彻底删除')),
        );
        _loadTrashItems();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('删除失败: $e')),
        );
      }
    }
  }

  Future<void> _restoreSelected() async {
    for (final id in _selectedIds) {
      await _restoreItem(id);
    }
    setState(() {
      _isMultiSelectMode = false;
      _selectedIds.clear();
    });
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

    if (confirmed != true) return;

    for (final id in _selectedIds) {
      final dbHelper = ref.read(databaseHelperProvider);
      final db = await dbHelper.database;
      await db.delete('trash_items', where: 'id = ?', whereArgs: [id]);
    }

    setState(() {
      _isMultiSelectMode = false;
      _selectedIds.clear();
    });
    _loadTrashItems();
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
              : RefreshIndicator(
                  onRefresh: _loadTrashItems,
                  child: ListView.builder(
                    itemCount: _trashItems.length,
                    itemBuilder: (context, index) {
                      final item = _trashItems[index];
                      final daysLeft = item.daysUntilPermanentDelete;

                      return Dismissible(
                        key: Key(item.id),
                        direction: DismissDirection.horizontal,
                        background: Container(
                          color: AppColors.success,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: 20),
                          child: const Icon(Icons.restore, color: Colors.white),
                        ),
                        secondaryBackground: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete_forever, color: Colors.white),
                        ),
                        confirmDismiss: (direction) async {
                          if (direction == DismissDirection.startToEnd) {
                            await _restoreItem(item.id);
                            return false;
                          } else {
                            await _permanentDeleteItem(item.id);
                            return false;
                          }
                        },
                        child: ListTile(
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
                              : CircleAvatar(
                                  backgroundColor: Colors.grey[300],
                                  child: const Icon(Icons.receipt, color: Colors.grey),
                                ),
                          title: Text(
                            item.ticketData['title'] as String? ?? '未知票据',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '剩余 $daysLeft 天',
                            style: TextStyle(
                              color: daysLeft <= 7 ? Colors.orange : null,
                            ),
                          ),
                          trailing: _isMultiSelectMode
                              ? null
                              : PopupMenuButton<String>(
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'restore',
                                      child: Row(
                                        children: [
                                          Icon(Icons.restore, size: 20),
                                          SizedBox(width: 8),
                                          Text('恢复'),
                                        ],
                                      ),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(Icons.delete_forever, size: 20, color: Colors.red),
                                          SizedBox(width: 8),
                                          Text('彻底删除', style: TextStyle(color: Colors.red)),
                                        ],
                                      ),
                                    ),
                                  ],
                                  onSelected: (value) {
                                    if (value == 'restore') {
                                      _restoreItem(item.id);
                                    } else if (value == 'delete') {
                                      _permanentDeleteItem(item.id);
                                    }
                                  },
                                ),
                          onLongPress: () {
                            setState(() {
                              _isMultiSelectMode = true;
                              _selectedIds.add(item.id);
                            });
                          },
                          onTap: () {
                            if (_isMultiSelectMode) {
                              setState(() {
                                if (_selectedIds.contains(item.id)) {
                                  _selectedIds.remove(item.id);
                                } else {
                                  _selectedIds.add(item.id);
                                }
                                if (_selectedIds.isEmpty) {
                                  _isMultiSelectMode = false;
                                }
                              });
                            }
                          },
                        ),
                      );
                    },
                  ),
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
}

class TrashItem {
  final String id;
  final String ticketId;
  final DateTime deleteTime;
  final Map<String, dynamic> ticketData;

  TrashItem({
    required this.id,
    required this.ticketId,
    required this.deleteTime,
    required this.ticketData,
  });

  int get daysUntilPermanentDelete {
    final expireDate = deleteTime.add(const Duration(days: 30));
    final remaining = expireDate.difference(DateTime.now()).inDays;
    return remaining > 0 ? remaining : 0;
  }
}
