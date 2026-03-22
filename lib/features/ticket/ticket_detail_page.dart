import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/app_colors.dart';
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
  int _currentImageIndex = 0;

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
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _shareTicket() async {
    if (_ticket == null) return;

    final shareText = '''
${_ticket.title}
${_ticket.location != null ? '位置: ${_ticket.location}\n' : ''}
${_ticket.remark != null ? '备注: ${_ticket.remark}\n' : ''}
${_ticket.ocrText != null ? '识别内容: ${_ticket.ocrText}' : ''}
''';

    await Share.share(shareText, subject: _ticket.title);
  }

  Future<void> _copyOcrText() async {
    if (_ticket?.ocrText != null) {
      await Clipboard.setData(ClipboardData(text: _ticket!.ocrText!));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('已复制到剪贴板')),
        );
      }
    }
  }

  void _openImageEdit(String imagePath, String imageId) {
    context.push('/image-edit', extra: {
      'imagePath': imagePath,
      'ticketId': widget.ticketId,
      'imageId': imageId,
    });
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
          PopupMenuButton<String>(
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'share',
                child: Row(
                  children: [
                    Icon(Icons.share, size: 20),
                    SizedBox(width: 8),
                    Text('分享'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'copy',
                child: Row(
                  children: [
                    Icon(Icons.copy, size: 20),
                    SizedBox(width: 8),
                    Text('复制识别内容'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'private',
                child: Row(
                  children: [
                    Icon(Icons.lock, size: 20),
                    SizedBox(width: 8),
                    Text('设为私密'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, size: 20, color: Colors.red),
                    SizedBox(width: 8),
                    Text('删除', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
            onSelected: (value) {
              switch (value) {
                case 'share':
                  _shareTicket();
                  break;
                case 'copy':
                  _copyOcrText();
                  break;
                case 'delete':
                  _deleteTicket();
                  break;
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
              : RefreshIndicator(
                  onRefresh: _loadTicket,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildImageCarousel(),
                        _buildInfoSection(),
                      ],
                    ),
                  ),
                ),
      bottomNavigationBar: _ticket != null
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.paddingMd),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _showAddToCollectionDialog,
                        icon: const Icon(Icons.folder),
                        label: const Text('添加到合集'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _moveToTrash,
                        icon: const Icon(Icons.delete),
                        label: const Text('移入回收站'),
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildImageCarousel() {
    if (_ticket.images.isEmpty) {
      return Container(
        height: 200,
        color: Colors.grey[200],
        child: const Center(
          child: Icon(Icons.image, size: 64, color: Colors.grey),
        ),
      );
    }

    return Stack(
      children: [
        SizedBox(
          height: 300,
          child: PageView.builder(
            itemCount: _ticket.images.length,
            onPageChanged: (index) {
              setState(() => _currentImageIndex = index);
            },
            itemBuilder: (context, index) {
              final image = _ticket.images[index];
              return GestureDetector(
                onLongPress: () => _openImageEdit(image.localPath, image.id),
                child: Image.file(
                  File(image.localPath),
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey[200],
                    child: const Icon(Icons.broken_image, size: 64),
                  ),
                ),
              );
            },
          ),
        ),
        if (_ticket.images.length > 1)
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_ticket.images.length, (index) {
                return Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index == _currentImageIndex
                        ? AppColors.primary
                        : Colors.white.withValues(alpha: 0.5),
                  ),
                );
              }),
            ),
          ),
        Positioned(
          bottom: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              '${_currentImageIndex + 1}/${_ticket.images.length}',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ),
        Positioned(
          top: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.edit, color: Colors.white, size: 20),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSection() {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.paddingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_ticket.isPrivate) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock, size: 16, color: AppColors.warning),
                  SizedBox(width: 4),
                  Text('私密票据', style: TextStyle(color: AppColors.warning, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (_ticket.tags.isNotEmpty) ...[
            Text(
              '标签',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: _ticket.tags.map<Widget>((tag) {
                return InkWell(
                  onTap: () {
                    context.push('/search?tagId=${tag.id}');
                  },
                  child: Chip(
                    label: Text(tag.name),
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (_ticket.location != null) ...[
            _buildInfoRow(
              icon: Icons.location_on,
              label: '位置',
              value: _ticket.location!,
              onTap: () {},
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (_ticket.remark != null && _ticket.remark!.isNotEmpty) ...[
            Text(
              '备注',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.paddingMd),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: Text(_ticket.remark!),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (_ticket.ocrText != null && _ticket.ocrText!.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'OCR 识别内容',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy, size: 20),
                  onPressed: _copyOcrText,
                  tooltip: '复制',
                ),
              ],
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.paddingMd),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: SelectableText(
                _ticket.ocrText!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          _buildInfoRow(
            icon: Icons.access_time,
            label: '创建时间',
            value: _formatDateTime(_ticket.createTime),
          ),
          if (_ticket.lastModifyTime != _ticket.createTime) ...[
            const SizedBox(height: AppSpacing.sm),
            _buildInfoRow(
              icon: Icons.update,
              label: '最后修改',
              value: _formatDateTime(_ticket.lastModifyTime),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondaryLight),
          const SizedBox(width: AppSpacing.sm),
          Text(
            '$label: ',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondaryLight,
                ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} '
        '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void _showAddToCollectionDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(AppSpacing.paddingMd),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '添加到合集',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              ListTile(
                leading: const Icon(Icons.create_new_folder),
                title: const Text('创建新合集'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.folder),
                title: const Text('工作'),
                subtitle: const Text('3 个票据'),
              ),
              ListTile(
                leading: const Icon(Icons.folder),
                title: const Text('生活'),
                subtitle: const Text('5 个票据'),
              ),
            ],
          ),
        );
      },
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
      if (mounted) {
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
      if (mounted) {
        context.pop();
      }
    }
  }
}
