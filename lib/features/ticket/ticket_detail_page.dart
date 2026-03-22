import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/providers.dart';
import '../../shared/widgets/empty_state_widget.dart';

class TicketDetailPage extends ConsumerStatefulWidget {
  final String ticketId;

  const TicketDetailPage({super.key, required this.ticketId});

  @override
  ConsumerState<TicketDetailPage> createState() => _TicketDetailPageState();
}

class _TicketDetailPageState extends ConsumerState<TicketDetailPage> {
  dynamic _ticket;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTicket();
  }

  Future<void> _loadTicket() async {
    try {
      final ticketRepo = ref.read(ticketRepositoryProvider);
      final ticket = await ticketRepo.getTicketById(widget.ticketId);
      setState(() {
        _ticket = ticket;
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
        title: Text(_ticket?.title ?? '票据详情'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.push('/ticket/${widget.ticketId}/edit'),
          ),
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'share', child: Text('分享')),
              const PopupMenuItem(value: 'delete', child: Text('删除')),
              const PopupMenuItem(value: 'private', child: Text('设为私密')),
            ],
            onSelected: (value) {
              if (value == 'delete') {
                _deleteTicket();
              }
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _ticket == null
              ? const EmptyStateWidget(
                  icon: Icons.error_outline,
                  title: '票据不存在',
                  message: '该票据可能已被删除',
                )
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_ticket.images.isNotEmpty)
                        SizedBox(
                          height: 300,
                          child: PageView.builder(
                            itemCount: _ticket.images.length,
                            itemBuilder: (context, index) {
                              return Container(
                                color: Colors.grey[200],
                                child: const Icon(Icons.image, size: 100),
                              );
                            },
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.paddingMd),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_ticket.tags.isNotEmpty) ...[
                              Wrap(
                                spacing: AppSpacing.sm,
                                children: _ticket.tags.map<Widget>((tag) {
                                  return Chip(
                                    label: Text(tag.name),
                                    onDeleted: () {},
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: AppSpacing.md),
                            ],
                            if (_ticket.location != null) ...[
                              Row(
                                children: [
                                  const Icon(Icons.location_on, size: 20),
                                  const SizedBox(width: AppSpacing.xs),
                                  Expanded(child: Text(_ticket.location!)),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.md),
                            ],
                            if (_ticket.remark != null) ...[
                              Text(
                                '备注',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(_ticket.remark!),
                              const SizedBox(height: AppSpacing.md),
                            ],
                            if (_ticket.ocrText != null) ...[
                              ExpansionTile(
                                title: const Text('OCR 识别内容'),
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(AppSpacing.paddingMd),
                                    child: SelectableText(_ticket.ocrText!),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.paddingMd),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.folder),
                  label: const Text('添加到合集'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _moveToTrash(),
                  icon: const Icon(Icons.delete),
                  label: const Text('移入回收站'),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _moveToTrash() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('移入回收站'),
        content: const Text('确定要将此票据移入回收站吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('确定'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final ticketRepo = ref.read(ticketRepositoryProvider);
      await ticketRepo.deleteTicket(widget.ticketId);
      if (context.mounted) {
        context.pop();
      }
    }
  }

  Future<void> _deleteTicket() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除票据'),
        content: const Text('确定要永久删除此票据吗？此操作不可恢复。'),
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
      final ticketRepo = ref.read(ticketRepositoryProvider);
      await ticketRepo.deleteTicket(widget.ticketId);
      if (context.mounted) {
        context.pop();
      }
    }
  }
}
