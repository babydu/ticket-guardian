import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/providers.dart';
import '../../data/services/auth_service.dart';
import '../../shared/widgets/empty_state_widget.dart';

final homeProvider = StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  return HomeNotifier(ref);
});

class HomeState {
  final List<dynamic> tickets;
  final bool isLoading;
  final bool hasMore;
  final String? selectedTagId;
  final String? selectedCollectionId;
  final String? selectedLocation;

  const HomeState({
    this.tickets = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.selectedTagId,
    this.selectedCollectionId,
    this.selectedLocation,
  });

  HomeState copyWith({
    List<dynamic>? tickets,
    bool? isLoading,
    bool? hasMore,
    String? selectedTagId,
    String? selectedCollectionId,
    String? selectedLocation,
  }) {
    return HomeState(
      tickets: tickets ?? this.tickets,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      selectedTagId: selectedTagId ?? this.selectedTagId,
      selectedCollectionId: selectedCollectionId ?? this.selectedCollectionId,
      selectedLocation: selectedLocation ?? this.selectedLocation,
    );
  }
}

class HomeNotifier extends StateNotifier<HomeState> {
  final Ref _ref;

  HomeNotifier(this._ref) : super(const HomeState());

  Future<void> loadTickets() async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true);

    try {
      final ticketRepo = _ref.read(ticketRepositoryProvider);
      final tickets = await ticketRepo.getTicketList(
        collectionId: state.selectedCollectionId,
        tagId: state.selectedTagId,
        limit: 20,
      );

      state = state.copyWith(
        tickets: tickets,
        isLoading: false,
        hasMore: tickets.length >= 20,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> refresh() async {
    state = state.copyWith(tickets: [], hasMore: true);
    await loadTickets();
  }

  void setFilter({String? tagId, String? collectionId, String? location}) {
    state = state.copyWith(
      selectedTagId: tagId,
      selectedCollectionId: collectionId,
      selectedLocation: location,
    );
    loadTickets();
  }

  void clearFilter() {
    state = const HomeState();
    loadTickets();
  }
}

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(homeProvider.notifier).loadTickets();
    });
  }

  Future<void> _pickImages(ImageSource source) async {
    try {
      final images = await _imagePicker.pickMultiImage(limit: 9);
      if (images.isNotEmpty && mounted) {
        context.push('/ticket/new', extra: {'images': images.map((e) => e.path).toList()});
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('选择图片失败: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authServiceProvider);
    final homeState = ref.watch(homeProvider);

    if (authState.state == AuthState.unauthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/login');
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        leading: IconButton(
          icon: CircleAvatar(
            backgroundColor: AppColors.primary,
            child: const Icon(Icons.person, color: Colors.white),
          ),
          onPressed: () => context.push('/profile'),
        ),
        title: const Text('票夹管家'),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
        ],
      ),
      endDrawer: _buildDrawer(context),
      body: RefreshIndicator(
        onRefresh: () => ref.read(homeProvider.notifier).refresh(),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.paddingMd),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () => context.push('/search'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.paddingMd,
                          vertical: AppSpacing.paddingSm,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                          border: Border.all(
                            color: Theme.of(context).dividerColor,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.search, color: AppColors.textSecondaryLight),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              '搜索票据',
                              style: TextStyle(color: Theme.of(context).hintColor),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _buildUploadCard(),
                    const SizedBox(height: AppSpacing.md),
                    _buildFilterDropdown(),
                  ],
                ),
              ),
            ),
            if (homeState.tickets.isEmpty && !homeState.isLoading)
              SliverFillRemaining(
                child: EmptyStateWidget(
                  icon: Icons.receipt_long,
                  title: '暂无票据',
                  message: '点击上方按钮添加您的第一张票据',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.paddingMd),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.8,
                    crossAxisSpacing: AppSpacing.sm,
                    mainAxisSpacing: AppSpacing.sm,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index >= homeState.tickets.length) {
                        return null;
                      }
                      final ticket = homeState.tickets[index];
                      return _buildTicketCard(ticket);
                    },
                    childCount: homeState.tickets.length,
                  ),
                ),
              ),
            if (homeState.isLoading)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.paddingLg),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.paddingMd),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _pickImages(ImageSource.camera),
              icon: const Icon(Icons.camera_alt),
              label: const Text('拍照'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _pickImages(ImageSource.gallery),
              icon: const Icon(Icons.photo_library),
              label: const Text('相册'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown() {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            decoration: const InputDecoration(
              labelText: '标签',
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            items: const [
              DropdownMenuItem(value: null, child: Text('全部标签')),
              DropdownMenuItem(value: '1', child: Text('证件')),
              DropdownMenuItem(value: '2', child: Text('门票')),
              DropdownMenuItem(value: '3', child: Text('发票')),
            ],
            onChanged: (value) {
              ref.read(homeProvider.notifier).setFilter(tagId: value);
            },
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: DropdownButtonFormField<String>(
            decoration: const InputDecoration(
              labelText: '合集',
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            items: const [
              DropdownMenuItem(value: null, child: Text('全部合集')),
              DropdownMenuItem(value: '1', child: Text('工作')),
              DropdownMenuItem(value: '2', child: Text('生活')),
            ],
            onChanged: (value) {
              ref.read(homeProvider.notifier).setFilter(collectionId: value);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTicketCard(dynamic ticket) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/ticket/${ticket.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                color: AppColors.surfaceLight,
                child: ticket.images.isNotEmpty
                    ? Image.asset(
                        ticket.images.first.localPath,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.receipt,
                          size: 48,
                          color: AppColors.textSecondaryLight,
                        ),
                      )
                    : const Icon(
                        Icons.receipt,
                        size: 48,
                        color: AppColors.textSecondaryLight,
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.paddingSm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ticket.title,
                    style: Theme.of(context).textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _formatDate(ticket.createTime),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: AppColors.primary,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 40, color: AppColors.primary),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  ref.read(authServiceProvider).currentUser?.phoneNumber ?? '游客用户',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: const Text('回收站'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.pop(context);
              context.push('/trash');
            },
          ),
          ListTile(
            leading: const Icon(Icons.label_outline),
            title: const Text('标签管理'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.pop(context);
              context.push('/tags');
            },
          ),
          ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: const Text('合集管理'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.pop(context);
              context.push('/collections');
            },
          ),
          ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: const Text('数据备份与恢复'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.pop(context);
              context.push('/backup');
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('设置'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.pop(context);
              context.push('/settings');
            },
          ),
          ListTile(
            leading: const Icon(Icons.workspace_premium_outlined),
            title: const Text('会员中心'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.pop(context);
              context.push('/member');
            },
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('帮助与反馈'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.pop(context);
              context.push('/help');
            },
          ),
        ],
      ),
    );
  }
}
