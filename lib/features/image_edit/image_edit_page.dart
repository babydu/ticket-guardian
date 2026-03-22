import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/providers.dart';
import '../../data/services/image_service.dart';

enum EditMode { none, crop, rotate, enhance }

class ImageEditPage extends ConsumerStatefulWidget {
  final String imagePath;
  final String ticketId;
  final String imageId;

  const ImageEditPage({
    super.key,
    required this.imagePath,
    required this.ticketId,
    required this.imageId,
  });

  @override
  ConsumerState<ImageEditPage> createState() => _ImageEditPageState();
}

class _ImageEditPageState extends ConsumerState<ImageEditPage> {
  EditMode _editMode = EditMode.none;
  int _rotationDegrees = 0;
  bool _isProcessing = false;

  Future<void> _cropImage() async {
    setState(() => _isProcessing = true);

    try {
      final imageService = ref.read(imageServiceProvider);
      final resultPath = await imageService.cropImage(
        widget.imagePath,
        const CropRect(x: 0, y: 0, width: 1000, height: 1000),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('裁剪完成: $resultPath')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('裁剪失败: $e')),
        );
      }
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _rotateImage(int degrees) async {
    setState(() => _isProcessing = true);

    try {
      final imageService = ref.read(imageServiceProvider);
      _rotationDegrees = (_rotationDegrees + degrees) % 360;
      final resultPath = await imageService.rotateImage(widget.imagePath, _rotationDegrees);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('旋转完成')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('旋转失败: $e')),
        );
      }
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _enhanceImage() async {
    setState(() => _isProcessing = true);

    try {
      final imageService = ref.read(imageServiceProvider);
      final resultPath = await imageService.enhanceImage(widget.imagePath);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('增强完成')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('增强失败: $e')),
        );
      }
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _saveChanges({bool createNew = false}) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('保存图片'),
        content: Text(createNew ? '保存为新副本？' : '替换原图？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(createNew ? '保存为新副本' : '替换原图'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('编辑图片'),
        actions: [
          TextButton(
            onPressed: _isProcessing ? null : () => _saveChanges(),
            child: const Text('保存'),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _isProcessing
                ? const Center(child: CircularProgressIndicator())
                : InteractiveViewer(
                    minScale: 0.5,
                    maxScale: 4.0,
                    child: Center(
                      child: Transform.rotate(
                        angle: _rotationDegrees * 3.14159 / 180,
                        child: Image.file(
                          File(widget.imagePath),
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.broken_image,
                            size: 100,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
          _buildToolbar(),
        ],
      ),
    );
  }

  Widget _buildToolbar() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.paddingMd),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildToolButton(
                  icon: Icons.crop,
                  label: '裁剪',
                  isSelected: _editMode == EditMode.crop,
                  onTap: () {
                    setState(() {
                      _editMode = _editMode == EditMode.crop ? EditMode.none : EditMode.crop;
                    });
                  },
                ),
                _buildToolButton(
                  icon: Icons.rotate_right,
                  label: '旋转',
                  isSelected: _editMode == EditMode.rotate,
                  onTap: () {
                    setState(() {
                      _editMode = _editMode == EditMode.rotate ? EditMode.none : EditMode.rotate;
                    });
                  },
                ),
                _buildToolButton(
                  icon: Icons.auto_fix_high,
                  label: '增强',
                  isSelected: _editMode == EditMode.enhance,
                  onTap: () {
                    setState(() {
                      _editMode = _editMode == EditMode.enhance ? EditMode.none : EditMode.enhance;
                    });
                  },
                ),
              ],
            ),
            if (_editMode == EditMode.rotate) ...[
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _rotateImage(-90),
                    icon: const Icon(Icons.rotate_90_degrees_ccw),
                    label: const Text('左转 90°'),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  OutlinedButton.icon(
                    onPressed: () => _rotateImage(90),
                    icon: const Icon(Icons.rotate_90_degrees_cw_outlined),
                    label: const Text('右转 90°'),
                  ),
                ],
              ),
            ],
            if (_editMode == EditMode.crop) ...[
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  ChoiceChip(
                    label: const Text('1:1'),
                    selected: false,
                    onSelected: (_) => _cropImage(),
                  ),
                  ChoiceChip(
                    label: const Text('4:3'),
                    selected: false,
                    onSelected: (_) => _cropImage(),
                  ),
                  ChoiceChip(
                    label: const Text('16:9'),
                    selected: false,
                    onSelected: (_) => _cropImage(),
                  ),
                  ChoiceChip(
                    label: const Text('自由'),
                    selected: false,
                    onSelected: (_) => _cropImage(),
                  ),
                ],
              ),
            ],
            if (_editMode == EditMode.enhance) ...[
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  ChoiceChip(
                    avatar: const Icon(Icons.contrast, size: 18),
                    label: const Text('增强对比'),
                    selected: false,
                    onSelected: (_) => _enhanceImage(),
                  ),
                  ChoiceChip(
                    avatar: const Icon(Icons.blur_off, size: 18),
                    label: const Text('降噪'),
                    selected: false,
                    onSelected: (_) => _enhanceImage(),
                  ),
                  ChoiceChip(
                    avatar: const Icon(Icons.tune, size: 18),
                    label: const Text('自动优化'),
                    selected: false,
                    onSelected: (_) => _enhanceImage(),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildToolButton({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.paddingMd,
          vertical: AppSpacing.paddingSm,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : null,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : null,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? AppColors.primary : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
