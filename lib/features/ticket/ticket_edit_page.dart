import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/providers.dart';
import '../../data/models/ticket_model.dart';
import '../../data/models/image_model.dart';
import '../../data/models/tag_model.dart';
import '../../data/models/collection_model.dart';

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
  final _ocrTextController = TextEditingController();
  final _uuid = const Uuid();
  final _imagePicker = ImagePicker();

  List<String> _imagePaths = [];
  List<TagModel> _allTags = [];
  List<String> _selectedTagIds = [];
  List<String> _recommendedTags = [];
  List<CollectionModel> _allCollections = [];
  String? _selectedCollectionId;
  bool _isPrivate = false;
  bool _isLoading = false;
  bool _isRecognizing = false;
  double _downloadProgress = 0.0;
  bool _isDownloading = false;

  @override
  void initState() {
    super.initState();
    _imagePaths = widget.images ?? [];
    _loadTags();
    _loadCollections();

    if (widget.ticketId != null) {
      _loadTicket();
    } else {
      _titleController.text = '未命名-${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _loadTags() async {
    final authService = ref.read(authServiceProvider);
    final user = authService.currentUser;
    if (user == null) return;

    final tagRepo = ref.read(tagRepositoryProvider);
    final tags = await tagRepo.getTagList(user.id);
    setState(() {
      _allTags = tags;
    });
  }

  Future<void> _loadCollections() async {
    final authService = ref.read(authServiceProvider);
    final user = authService.currentUser;
    if (user == null) return;

    final collectionRepo = ref.read(collectionRepositoryProvider);
    final collections = await collectionRepo.getCollectionList(user.id);
    setState(() {
      _allCollections = collections;
    });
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
        _ocrTextController.text = ticket.ocrText ?? '';
        _imagePaths = ticket.images.map((e) => e.localPath).toList();
        _selectedTagIds = ticket.tags.map((e) => e.id).toList();
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _remarkController.dispose();
    _locationController.dispose();
    _ocrTextController.dispose();
    super.dispose();
  }

  Future<void> _recognizeText() async {
    if (_imagePaths.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先添加图片')),
      );
      return;
    }

    final ocrService = ref.read(ocrServiceProvider);
    final isModelReady = await ocrService.isModelDownloaded();

    if (!isModelReady) {
      setState(() => _isDownloading = true);
      try {
        await ocrService.downloadModel((progress) {
          setState(() => _downloadProgress = progress);
        });
      } finally {
        setState(() => _isDownloading = false);
      }
    }

    setState(() => _isRecognizing = true);

    try {
      final authService = ref.read(authServiceProvider);
      final user = authService.currentUser;
      final preferLocal = user?.ocrMode != 'cloud_first';

      final result = await ocrService.recognize(_imagePaths.first, preferLocal: preferLocal);

      setState(() {
        _ocrTextController.text = result.text;
      });

      await _updateRecommendedTags(result.text);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('识别失败: $e')),
        );
      }
    } finally {
      setState(() => _isRecognizing = false);
    }
  }

  Future<void> _updateRecommendedTags(String text) async {
    final ocrService = ref.read(ocrServiceProvider);
    try {
      final recommended = await ocrService.recommendTags(text);
      setState(() {
        _recommendedTags = recommended;
      });
    } catch (e) {
    }
  }

  void _addRecommendedTag(String tagName) {
    final existingTag = _allTags.where((t) => t.name == tagName).firstOrNull;
    if (existingTag != null) {
      if (!_selectedTagIds.contains(existingTag.id)) {
        setState(() {
          _selectedTagIds.add(existingTag.id);
        });
      }
    } else {
      _showCreateTagDialog(tagName);
    }
    _recommendedTags.remove(tagName);
  }

  Future<void> _showCreateTagDialog(String tagName) async {
    final controller = TextEditingController(text: tagName);

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('创建标签'),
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
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('创建'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      final authService = ref.read(authServiceProvider);
      final user = authService.currentUser;
      if (user == null) return;

      final tagRepo = ref.read(tagRepositoryProvider);
      final newTag = TagModel(
        id: const Uuid().v4(),
        name: result,
        userId: user.id,
      );
      await tagRepo.createTag(newTag);
      await _loadTags();

      final createdTag = _allTags.where((t) => t.name == result).firstOrNull;
      if (createdTag != null) {
        setState(() {
          _selectedTagIds.add(createdTag.id);
        });
      }
    }
  }

  Future<void> _addMoreImages() async {
    final images = await _imagePicker.pickMultiImage(limit: 9 - _imagePaths.length);
    if (images.isNotEmpty) {
      setState(() {
        _imagePaths.addAll(images.map((e) => e.path));
      });
    }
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

      final ticketRepo = ref.read(ticketRepositoryProvider);
      final imageService = ref.read(imageServiceProvider);

      final ticketId = widget.ticketId ?? _uuid.v4();
      final now = DateTime.now();

      final ticket = TicketModel(
        id: ticketId,
        title: _titleController.text.trim(),
        ocrText: _ocrTextController.text.trim().isEmpty ? null : _ocrTextController.text.trim(),
        collectionId: _selectedCollectionId,
        location: _locationController.text.trim().isEmpty ? null : _locationController.text.trim(),
        remark: _remarkController.text.trim().isEmpty ? null : _remarkController.text.trim(),
        createTime: now,
        isPrivate: _isPrivate,
        lastModifyTime: now,
      );

      await ticketRepo.saveTicket(ticket);

      for (int i = 0; i < _selectedTagIds.length; i++) {
        await ticketRepo.addTagToTicket(ticketId, _selectedTagIds[i]);
      }

      for (int i = 0; i < _imagePaths.length; i++) {
        final compressedPath = await imageService.compressImage(_imagePaths[i]);
        final thumbnailPath = await imageService.generateThumbnail(_imagePaths[i]);

        final image = TicketImageModel(
          id: _uuid.v4(),
          ticketId: ticketId,
          localPath: compressedPath,
          thumbnailPath: thumbnailPath,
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
              '图片 (${_imagePaths.length}/9)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 120,
              child: Row(
                children: [
                  if (_imagePaths.length < 9)
                    GestureDetector(
                      onTap: _addMoreImages,
                      child: Container(
                        width: 100,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                          border: Border.all(color: Colors.grey[400]!, style: BorderStyle.solid),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add, size: 32, color: Colors.grey),
                            SizedBox(height: 4),
                            Text('添加图片', style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      ),
                    ),
                  Expanded(
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _imagePaths.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(left: AppSpacing.sm),
                          child: Stack(
                            children: [
                              Container(
                                width: 100,
                                height: 120,
                                decoration: BoxDecoration(
                                  color: Colors.grey[200],
                                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                                  child: Image.file(
                                    File(_imagePaths[index]),
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 40),
                                  ),
                                ),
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
                                    child: const Icon(Icons.close, size: 16, color: Colors.white),
                                  ),
                                ),
                              ),
                              if (index == 0)
                                Positioned(
                                  bottom: 4,
                                  left: 4,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      '封面',
                                      style: TextStyle(color: Colors.white, fontSize: 10),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (_isDownloading)
              Column(
                children: [
                  LinearProgressIndicator(value: _downloadProgress),
                  const SizedBox(height: AppSpacing.sm),
                  Text('下载 OCR 模型: ${(_downloadProgress * 100).toInt()}%'),
                ],
              )
            else
              OutlinedButton.icon(
                onPressed: _isRecognizing ? null : _recognizeText,
                icon: _isRecognizing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.text_fields),
                label: Text(_isRecognizing ? '识别中...' : '识别文字'),
              ),
            if (_ocrTextController.text.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _ocrTextController,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'OCR 识别结果',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            if (_recommendedTags.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                '推荐标签',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: _recommendedTags.map((tag) {
                  return ActionChip(
                    label: Text(tag),
                    onPressed: () => _addRecommendedTag(tag),
                    avatar: const Icon(Icons.add, size: 16),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Text(
              '已选标签',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            if (_selectedTagIds.isEmpty)
              Text(
                '点击上方推荐标签添加',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                    ),
              )
            else
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: _selectedTagIds.map((tagId) {
                  final tag = _allTags.where((t) => t.id == tagId).firstOrNull;
                  if (tag == null) return const SizedBox();
                  return Chip(
                    label: Text(tag.name),
                    onDeleted: () {
                      setState(() {
                        _selectedTagIds.remove(tagId);
                      });
                    },
                  );
                }).toList(),
              ),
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
              value: _selectedCollectionId,
              decoration: const InputDecoration(
                labelText: '合集',
              ),
              items: [
                const DropdownMenuItem(value: null, child: Text('无')),
                ..._allCollections.map((c) {
                  return DropdownMenuItem(value: c.id, child: Text(c.name));
                }),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedCollectionId = value;
                });
              },
            ),
            const SizedBox(height: AppSpacing.md),
            SwitchListTile(
              title: const Text('私密'),
              subtitle: const Text('启用后需要密码才能查看'),
              value: _isPrivate,
              onChanged: (value) {
                setState(() {
                  _isPrivate = value;
                });
              },
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }
}
