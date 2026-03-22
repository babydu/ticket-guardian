import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/providers.dart';
import '../../data/models/ticket_model.dart';
import '../../data/models/image_model.dart';

class TicketEditPage extends ConsumerStatefulWidget {
  final String? ticketId;
  final List<String>? images;

  const TicketEditPage({super.key, this.ticketId, this.images});

  @override
  ConsumerState<TicketEditPage> createState() => _TicketEditPageState();
}

class _TicketEditPageState extends ConsumerState<TicketEditPage> {
  final _titleController = TextEditingController();
  final _remarkController = TextEditingController();
  final _locationController = TextEditingController();
  final _uuid = const Uuid();

  List<String> _imagePaths = [];
  List<String> _selectedTags = [];
  String? _selectedCollectionId;
  bool _isPrivate = false;
  bool _isLoading = false;
  bool _isRecognizing = false;
  String? _ocrText;

  @override
  void initState() {
    super.initState();
    _imagePaths = widget.images ?? [];

    if (widget.ticketId != null) {
      _loadTicket();
    } else {
      _titleController.text = '未命名-${DateTime.now().toString().substring(0, 10)}';
    }
  }

  Future<void> _loadTicket() async {
    final ticketRepo = ref.read(ticketRepositoryProvider);
    final ticket = await ticketRepo.getTicketById(widget.ticketId!);
    if (ticket != null) {
      setState(() {
        _titleController.text = ticket.title;
        _remarkController.text = ticket.remark ?? '';
        _locationController.text = ticket.location ?? '';
        _selectedCollectionId = ticket.collectionId;
        _isPrivate = ticket.isPrivate;
        _ocrText = ticket.ocrText;
        _imagePaths = ticket.images.map((e) => e.localPath).toList();
        _selectedTags = ticket.tags.map((e) => e.id).toList();
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _remarkController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _recognizeText() async {
    if (_imagePaths.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先添加图片')),
      );
      return;
    }

    setState(() => _isRecognizing = true);

    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isRecognizing = false;
      _ocrText = '这是模拟的 OCR 识别结果。\n实际使用时需要集成 RapidOCR 或讯飞 OCR。';
    });
  }

  Future<void> _saveTicket() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入标题')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authService = ref.read(authServiceProvider);
      final user = authService.currentUser;
      if (user == null) return;

      final ticketId = widget.ticketId ?? _uuid.v4();
      final now = DateTime.now();

      final ticket = TicketModel(
        id: ticketId,
        title: _titleController.text.trim(),
        ocrText: _ocrText,
        collectionId: _selectedCollectionId,
        location: _locationController.text.trim().isEmpty
            ? null
            : _locationController.text.trim(),
        remark: _remarkController.text.trim().isEmpty
            ? null
            : _remarkController.text.trim(),
        createTime: now,
        isPrivate: _isPrivate,
        lastModifyTime: now,
      );

      final ticketRepo = ref.read(ticketRepositoryProvider);
      await ticketRepo.saveTicket(ticket);

      for (int i = 0; i < _imagePaths.length; i++) {
        final image = TicketImageModel(
          id: _uuid.v4(),
          ticketId: ticketId,
          localPath: _imagePaths[i],
          thumbnailPath: _imagePaths[i],
          sortOrder: i,
        );
        await ticketRepo.saveImage(image);
      }

      if (mounted) {
        context.go('/ticket/$ticketId');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.ticketId == null ? '新建票据' : '编辑票据'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveTicket,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('保存'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.paddingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: '标题',
                hintText: '请输入票据标题',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '图片',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _imagePaths.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: Stack(
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                          ),
                          child: const Icon(Icons.image, size: 40),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _imagePaths.removeAt(index);
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: _recognizeText,
              icon: _isRecognizing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.text_fields),
              label: Text(_isRecognizing ? '识别中...' : '识别文字'),
            ),
            if (_ocrText != null) ...[
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: TextEditingController(text: _ocrText),
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'OCR 识别结果',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => _ocrText = value,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: '位置',
                hintText: '请输入或自动获取位置',
                prefixIcon: Icon(Icons.location_on),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _remarkController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: '备注',
                hintText: '请输入备注信息',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: '合集',
              ),
              items: const [
                DropdownMenuItem(value: null, child: Text('无')),
                DropdownMenuItem(value: '1', child: Text('工作')),
                DropdownMenuItem(value: '2', child: Text('生活')),
              ],
              onChanged: (value) {
                setState(() => _selectedCollectionId = value);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            SwitchListTile(
              title: const Text('私密'),
              subtitle: const Text('启用后需要密码才能查看'),
              value: _isPrivate,
              onChanged: (value) {
                setState(() => _isPrivate = value);
              },
            ),
          ],
        ),
      ),
    );
  }
}
