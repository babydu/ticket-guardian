# 票夹管家 - 技术设计文档

Feature Name: ticket-keeper
Updated: 2026-03-22

## 1. 概述

### 1.1 项目背景

"票夹管家"是一款个人票据收藏 App，基于 Flutter 框架开发，支持 iOS 和 Android 双平台。项目采用本地优先的隐私设计理念，OCR 识别优先使用本地 RapidOCR，确保持用户数据安全。

### 1.2 技术栈选择

- **框架**: Flutter 3.x
- **语言**: Dart
- **状态管理**: Riverpod 2.x
- **本地数据库**: sqflite + sqflite_sqlcipher
- **OCR 引擎**: RapidOCR (Flutter 插件) + 讯飞 OCR
- **图片处理**: flutter_image_compress, photo_view
- **路由管理**: go_router
- **云端存储**: 阿里云 OSS SDK, WebDAV 客户端

## 2. 系统架构

### 2.1 整体架构图

```mermaid
graph TB
    subgraph UI Layer
        HomePage[首页]
        SearchPage[搜索页]
        DetailPage[详情页]
        ProfilePage[个人中心]
        SettingsPage[设置页]
        MemberPage[会员中心]
        TrashPage[回收站]
        TagManagePage[标签管理]
        CollectionManagePage[合集管理]
        BackupPage[备份恢复]
        ImageEditPage[图片编辑]
    end

    subgraph Business Layer
        AuthService[认证服务]
        TicketService[票据服务]
        OCRService[OCR 服务]
        ImageService[图片服务]
        TagService[标签服务]
        CollectionService[合集服务]
        BackupService[备份服务]
        MemberService[会员服务]
    end

    subgraph Data Layer
        LocalDB[(本地数据库<br/>SQLite)]
        FileSystem[(文件系统)]
        OSSClient[(阿里云 OSS)]
        WebDAVClient[(WebDAV)]
    end

    subgraph OCR Engine
        RapidOCR[RapidOCR 本地引擎]
        IFlyOCR[讯飞云 OCR]
    end

    HomePage --> TicketService
    SearchPage --> TicketService
    DetailPage --> TicketService
    HomePage --> AuthService
    ProfilePage --> AuthService
    DetailPage --> OCRService
    OCRService --> RapidOCR
    OCRService --> IFlyOCR
    TicketService --> LocalDB
    ImageService --> FileSystem
    BackupService --> OSSClient
    BackupService --> WebDAVClient
```

### 2.2 模块职责

| 模块 | 职责 |
|------|------|
| UI Layer | 页面展示，用户交互，状态展示 |
| Business Layer | 业务逻辑处理，数据验证，流程编排 |
| Data Layer | 数据持久化，文件管理，云端通信 |
| OCR Engine | 文字识别，本地/云端识别 |

### 2.3 项目目录结构

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/
│   │   ├── app_colors.dart
│   │   ├── app_typography.dart
│   │   └── app_spacing.dart
│   ├── theme/
│   │   ├── app_theme.dart
│   │   └── dark_theme.dart
│   ├── router/
│   │   └── app_router.dart
│   ├── utils/
│   │   ├── image_utils.dart
│   │   ├── date_utils.dart
│   │   └── validators.dart
│   └── extensions/
│       └── string_extensions.dart
├── data/
│   ├── database/
│   │   ├── database_helper.dart
│   │   └── tables/
│   │       ├── user_table.dart
│   │       ├── ticket_table.dart
│   │       ├── image_table.dart
│   │       ├── tag_table.dart
│   │       ├── collection_table.dart
│   │       ├── trash_table.dart
│   │       └── operation_log_table.dart
│   ├── models/
│   │   ├── user_model.dart
│   │   ├── ticket_model.dart
│   │   ├── image_model.dart
│   │   ├── tag_model.dart
│   │   ├── collection_model.dart
│   │   ├── trash_item_model.dart
│   │   └── operation_log_model.dart
│   ├── repositories/
│   │   ├── user_repository.dart
│   │   ├── ticket_repository.dart
│   │   ├── image_repository.dart
│   │   ├── tag_repository.dart
│   │   ├── collection_repository.dart
│   │   └── backup_repository.dart
│   └── services/
│       ├── auth_service.dart
│       ├── ocr_service.dart
│       ├── image_service.dart
│       ├── backup_service.dart
│       ├── cloud_storage_service.dart
│       └── member_service.dart
├── features/
│   ├── home/
│   │   ├── home_page.dart
│   │   ├── widgets/
│   │   │   ├── app_bar_widget.dart
│   │   │   ├── search_bar_widget.dart
│   │   │   ├── upload_card_widget.dart
│   │   │   ├── filter_dropdown_widget.dart
│   │   │   └── ticket_grid_widget.dart
│   │   └── providers/
│   │       └── home_provider.dart
│   ├── auth/
│   │   ├── login_page.dart
│   │   └── providers/
│   │       └── auth_provider.dart
│   ├── profile/
│   │   ├── profile_page.dart
│   │   └── widgets/
│   │       └── storage_usage_widget.dart
│   ├── search/
│   │   ├── search_page.dart
│   │   └── providers/
│   │       └── search_provider.dart
│   ├── ticket/
│   │   ├── ticket_detail_page.dart
│   │   ├── ticket_edit_page.dart
│   │   ├── widgets/
│   │   │   ├── image_carousel_widget.dart
│   │   │   ├── tag_chip_widget.dart
│   │   │   ├── ocr_result_widget.dart
│   │   │   └── info_card_widget.dart
│   │   └── providers/
│   │       └── ticket_provider.dart
│   ├── image_edit/
│   │   ├── image_edit_page.dart
│   │   └── widgets/
│   │       └── edit_toolbar_widget.dart
│   ├── tag/
│   │   ├── tag_manage_page.dart
│   │   └── providers/
│   │       └── tag_provider.dart
│   ├── collection/
│   │   ├── collection_manage_page.dart
│   │   └── providers/
│   │       └── collection_provider.dart
│   ├── trash/
│   │   ├── trash_page.dart
│   │   └── providers/
│   │       └── trash_provider.dart
│   ├── backup/
│   │   ├── backup_page.dart
│   │   └── providers/
│   │       └── backup_provider.dart
│   ├── settings/
│   │   ├── settings_page.dart
│   │   └── widgets/
│   │       └── settings_tile_widget.dart
│   ├── member/
│   │   ├── member_page.dart
│   │   └── widgets/
│   │       └── member_benefit_widget.dart
│   └── help/
│       └── help_feedback_page.dart
└── shared/
    └── widgets/
        ├── loading_widget.dart
        ├── error_widget.dart
        ├── empty_state_widget.dart
        └── confirm_dialog_widget.dart
```

## 3. 数据模型

### 3.1 数据库 ER 图

```mermaid
erDiagram
    User ||--o{ Ticket : "owns"
    User ||--o{ Tag : "owns"
    User ||--o{ Collection : "owns"
    User {
        string id PK
        string phoneNumber
        string memberLevel
        int storageUsed
        int storageTotal
        string ocrMode
        boolean cloudBackupEnabled
        string theme
        datetime createdAt
    }

    Ticket ||--o{ TicketImage : "has"
    Ticket ||--o{ Tag : "tagged_with"
    Ticket ||--o| Collection : "belongs_to"
    Ticket ||--o| TrashItem : "deleted_to"
    Ticket {
        string id PK
        string title
        string ocrText
        string collectionId FK
        string location
        double latitude
        double longitude
        string remark
        datetime createTime
        datetime expireDate
        boolean isPrivate
        datetime lastModifyTime
    }

    TicketImage {
        string id PK
        string ticketId FK
        string localPath
        string thumbnailPath
        string remoteUrl
        int sortOrder
        boolean isBackedUp
    }

    Tag ||--o{ Ticket : "tags"
    Tag {
        string id PK
        string name
        int usageCount
        string userId FK
    }

    Collection ||--o{ Ticket : "contains"
    Collection {
        string id PK
        string name
        string userId FK
        string coverImageId FK
        datetime createTime
    }

    TrashItem {
        string id PK
        string ticketId FK
        string ticketSnapshot JSON
        datetime deleteTime
    }

    OperationLog {
        string id PK
        string ticketId
        string operationType
        datetime operateTime
        string userId
        string remark
    }
```

### 3.2 数据模型定义

```dart
// 用户模型
class UserModel {
  final String id;
  final String phoneNumber;
  final String memberLevel; // 'free' | 'pro'
  final int storageUsed;
  final int storageTotal;
  final String ocrMode; // 'local_first' | 'cloud_first'
  final bool cloudBackupEnabled;
  final String theme; // 'light' | 'dark' | 'system'
  final DateTime createdAt;
}

// 票据模型
class TicketModel {
  final String id;
  final String title;
  final String? ocrText;
  final String? collectionId;
  final String? location;
  final double? latitude;
  final double? longitude;
  final String? remark;
  final DateTime createTime;
  final DateTime? expireDate;
  final bool isPrivate;
  final DateTime lastModifyTime;
  final List<TicketImageModel> images;
  final List<TagModel> tags;
}

// 图片模型
class TicketImageModel {
  final String id;
  final String ticketId;
  final String localPath;
  final String thumbnailPath;
  final String? remoteUrl;
  final int sortOrder;
  final bool isBackedUp;
}

// 标签模型
class TagModel {
  final String id;
  final String name;
  final int usageCount;
}

// 合集模型
class CollectionModel {
  final String id;
  final String name;
  final String? coverImageId;
  final DateTime createTime;
  final int ticketCount;
}

// 回收站项模型
class TrashItemModel {
  final String id;
  final String ticketId;
  final String ticketSnapshot; // JSON
  final DateTime deleteTime;
}

// 操作日志模型
class OperationLogModel {
  final String id;
  final String ticketId;
  final String operationType; // 'delete' | 'restore' | 'backup'
  final DateTime operateTime;
  final String? remark;
}
```

## 4. 核心模块设计

### 4.1 认证服务

```dart
// 认证服务接口
abstract class AuthService {
  Future<void> sendSmsCode(String phoneNumber);
  Future<UserModel> verifySmsCode(String phoneNumber, String code);
  Future<UserModel?> getCurrentUser();
  Future<void> logout();
  Future<void> mergeGuestData(UserModel user);
}

// 游客数据合并策略
// 1. 遍历游客本地票据
// 2. 检查是否与已存在票据冲突（标题+创建时间相同）
// 3. 若冲突，提示用户选择覆盖/跳过/重命名
// 4. 若不冲突，直接导入
```

### 4.2 OCR 服务

```dart
// OCR 服务接口
abstract class OCRService {
  // 本地 OCR
  Future<bool> isModelDownloaded();
  Future<void> downloadModel(void Function(double) onProgress);
  Future<String> recognizeLocal(String imagePath);
  
  // 云端 OCR
  Future<String> recognizeCloud(String imagePath);
  
  // 标签推荐
  Future<List<String>> recommendTags(String text);
  
  // 结构化信息提取
  Future<OCRStructuredData> extractStructuredData(String text);
}

class OCRStructuredData {
  final List<DateTime>? dates;
  final List<String>? amounts;
  final List<String>? ticketNumbers;
}

// OCR 模式优先策略
// 1. 用户设置"本地优先"：优先调用本地识别，失败后提示切换云端
// 2. 用户设置"云端优先"：优先调用云端识别
// 3. 本地模型下载：仅在首次使用本地 OCR 时触发，Wi-Fi 下后台下载
```

### 4.3 图片服务

```dart
// 图片服务接口
abstract class ImageService {
  // 图片压缩
  Future<String> compressImage(String sourcePath);
  
  // 生成缩略图
  Future<String> generateThumbnail(String sourcePath);
  
  // 图片编辑
  Future<String> cropImage(String sourcePath, CropRect rect);
  Future<String> rotateImage(String sourcePath, int degrees);
  Future<String> enhanceImage(String sourcePath);
  
  // EXIF 信息提取
  Future<ExifData> extractExif(String imagePath);
}

// EXIF 数据结构
class ExifData {
  final DateTime? dateTime;
  final double? latitude;
  final double? longitude;
  final String? make;
  final String? model;
}
```

### 4.4 备份服务

```dart
// 备份服务接口
abstract class BackupService {
  // 导出
  Future<String> exportData(ExportOptions options);
  Future<void> autoBackup();
  
  // 导入
  Future<ImportResult> importData(String zipPath);
  Future<void> resolveConflict(String ticketId, ConflictResolution resolution);
}

enum ConflictResolution { overwrite, skip, rename }
enum ExportScope { all, byTag, byCollection }

// 导出文件结构
// export.zip/
// ├── metadata.json
// ├── images/
// │   ├── original/  (会员)
// │   └── thumbnail/
// └── manifest.json
```

### 4.5 会员服务

```dart
// 会员权益定义
class MemberBenefits {
  static const freeTier = MemberTier(
    storageLimit: 1024 * 1024 * 1024, // 1GB
    ticketLimit: 100,
    ocrLimitPerMonth: 50,
    canExportOriginal: false,
    canMultiDevice: false,
    canPrivacyBox: false,
    canThemeSkin: false,
  );
  
  static const proTier = MemberTier(
    storageLimit: 10 * 1024 * 1024 * 1024, // 10GB
    ticketLimit: -1, // unlimited
    ocrLimitPerMonth: -1,
    canExportOriginal: true,
    canMultiDevice: true,
    canPrivacyBox: true,
    canThemeSkin: true,
  );
}

// 试用机制
// - 新用户注册时自动设置试用到期时间 = now + 3天
// - 试用到期前 24 小时发送本地通知
```

## 5. 页面路由

```dart
// 路由配置 (go_router)
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, __) => HomePage()),
    GoRoute(path: '/login', builder: (_, __) => LoginPage()),
    GoRoute(path: '/search', builder: (_, __) => SearchPage()),
    GoRoute(path: '/ticket/:id', builder: (_, state) => TicketDetailPage(id: state.pathParameters['id']!)),
    GoRoute(path: '/ticket/:id/edit', builder: (_, state) => TicketEditPage(id: state.pathParameters['id'])),
    GoRoute(path: '/ticket/new', builder: (_, __) => TicketEditPage()),
    GoRoute(path: '/profile', builder: (_, __) => ProfilePage()),
    GoRoute(path: '/settings', builder: (_, __) => SettingsPage()),
    GoRoute(path: '/member', builder: (_, __) => MemberPage()),
    GoRoute(path: '/trash', builder: (_, __) => TrashPage()),
    GoRoute(path: '/tags', builder: (_, __) => TagManagePage()),
    GoRoute(path: '/collections', builder: (_, __) => CollectionManagePage()),
    GoRoute(path: '/backup', builder: (_, __) => BackupPage()),
    GoRoute(path: '/help', builder: (_, __) => HelpFeedbackPage()),
    GoRoute(path: '/image-edit', builder: (_, state) => ImageEditPage(imagePath: state.extra['imagePath'])),
  ],
);
```

## 6. 状态管理

使用 Riverpod 2.x 进行状态管理，按功能模块划分 providers：

```dart
// 首页状态
@riverpod
class HomeNotifier extends _$HomeNotifier {
  @override
  Future<List<TicketModel>> build() async {
    return ref.read(ticketRepositoryProvider).getTicketList();
  }
  
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(ticketRepositoryProvider).getTicketList());
  }
  
  Future<void> loadMore() async {
    // 实现分页加载
  }
}

// 票据编辑状态
@riverpod
class TicketEditNotifier extends _$TicketEditNotifier {
  @override
  TicketEditState build(String? ticketId) {
    if (ticketId != null) {
      return ref.read(ticketRepositoryProvider).getTicketById(ticketId);
    }
    return TicketEditState();
  }
  
  Future<void> recognizeText(String imagePath) async {
    state = state.copyWith(isRecognizing: true);
    final result = await ref.read(ocrServiceProvider).recognizeLocal(imagePath);
    state = state.copyWith(
      isRecognizing: false,
      ocrText: result,
      recommendedTags: await ref.read(ocrServiceProvider).recommendTags(result),
    );
  }
  
  Future<void> save() async {
    await ref.read(ticketRepositoryProvider).saveTicket(state.toModel());
  }
}
```

## 7. 依赖注入

```dart
// Provider 作用域配置
final serviceProviders = [
  Provider<DatabaseHelper>(create: (_) => DatabaseHelper()),
  Provider<AuthService>(create: (_) => AuthServiceImpl()),
  Provider<OCRService>(create: (_) => OCRServiceImpl()),
  Provider<ImageService>(create: (_) => ImageServiceImpl()),
  Provider<BackupService>(create: (_) => BackupServiceImpl()),
  Provider<CloudStorageService>(create: (_) => CloudStorageServiceImpl()),
];

// Repository 依赖
final repositoryProviders = [
  Provider<UserRepository>(create: (_) => UserRepository(_.read(databaseHelperProvider))),
  Provider<TicketRepository>(create: (_) => TicketRepository(_.read(databaseHelperProvider))),
  Provider<ImageRepository>(create: (_) => ImageRepository(_.read(databaseHelperProvider))),
  Provider<TagRepository>(create: (_) => TagRepository(_.read(databaseHelperProvider))),
  Provider<CollectionRepository>(create: (_) => CollectionRepository(_.read(databaseHelperProvider))),
];
```

## 8. 错误处理

### 8.1 错误类型定义

```dart
sealed class AppException {
  String get message;
  String? get code;
}

class NetworkException extends AppException {
  @override
  final String message = '网络连接失败，请检查网络设置';
}

class OCRException extends AppException {
  @override
  final String message = '文字识别失败，请重试或切换云端识别';
}

class StorageException extends AppException {
  @override
  final String message = '存储空间不足，请清理后重试';
}

class AuthException extends AppException {
  @override
  final String message = '验证码错误或已过期';
}
```

### 8.2 全局错误处理

```dart
// ErrorBoundary 包装首页
class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ErrorBoundary(
      onError: (error, stack) {
        // 记录错误日志
        // 显示友好错误提示
      },
      child: ...,
    );
  }
}
```

## 9. 性能优化策略

### 9.1 图片加载优化

```dart
// 三级缓存图片组件
class CachedImage extends StatelessWidget {
  final String imagePath;
  final Widget placeholder;
  
  @override
  Widget build(BuildContext context) {
    return Image(
      image: CachedNetworkImageProvider(imagePath),
      placeholder: (_, __) => placeholder,
      cacheManager: CacheManager(
        CacheStrategy.memoryFirst,
        maxSize: 100,
      ),
    );
  }
}

// 列表滚动优化
class TicketListView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: context, index) {
        return TicketListItem(
          ticket: items[index],
          isVisible: ref.read(visibilityProvider).isVisible(index),
        );
      },
    );
  }
}
```

### 9.2 数据库优化

```dart
// 创建索引
await db.execute('''
  CREATE INDEX IF NOT EXISTS idx_ticket_create_time ON tickets(create_time DESC);
  CREATE INDEX IF NOT EXISTS idx_ticket_collection ON tickets(collection_id);
  CREATE INDEX IF NOT EXISTS idx_ticket_tag ON ticket_tags(tag_id);
''');
```

### 9.3 启动优化

```dart
// 分包加载，非首屏组件延迟加载
import 'package:ticket_keeper/features/settings/settings_page.dart' deferred as settings;

// 首次使用时才加载
Future<void> goToSettings() async {
  await settings.loadLibrary();
  if (mounted) {
    Navigator.pushNamed(context, settings.SettingsPage.routeName);
  }
}
```

## 10. 安全设计

### 10.1 数据库加密

```dart
// 使用 SQLCipher 加密数据库
final db = await openDatabase(
  path,
  password: derivedKey, // 从用户密码派生的密钥
  driver: databaseFactorySqlCipher,
);
```

### 10.2 私密票据加密

```dart
// AES 加密私密图片
Future<String> encryptPrivateImage(String imagePath, String password) async {
  final key = deriveKey(password); // PBKDF2
  final imageBytes = await File(imagePath).readAsBytes();
  final encrypted = aesEncrypt(imageBytes, key);
  return encrypted.path;
}
```

### 10.3 二次确认

```dart
// 敏感操作二次确认
Future<bool> confirmSensitiveOperation(BuildContext context, String action) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => ConfirmDialog(
      title: '确认$action',
      content: '此操作不可恢复，确定要$action吗？',
      confirmText: '确认',
      cancelText: '取消',
    ),
  );
  return result ?? false;
}
```

## 11. 测试策略

### 11.1 单元测试

- Repository 数据操作测试
- Service 业务逻辑测试
- Util 工具函数测试

### 11.2 集成测试

- 票据创建流程测试
- OCR 识别流程测试
- 备份恢复流程测试

### 11.3 UI 测试

- 页面渲染测试
- 用户交互测试
- 导航流程测试

## 12. 实施计划

### 第一阶段：基础框架与用户系统（2 周）

1. 项目初始化（Flutter 项目创建、依赖配置）
2. 数据库设计与实现
3. 用户登录/注册页面
4. 首页布局框架
5. 折叠菜单实现
6. 个人中心页

### 第二阶段：核心票据管理（3 周）

1. 媒体选择器（拍照/相册）
2. 票据编辑页
3. RapidOCR 集成
4. OCR 结果处理与标签推荐
5. 票据详情页
6. 标签/合集管理页

### 第三阶段：增强功能（2 周）

1. 图片编辑功能
2. 备份导出/导入
3. 回收站功能
4. 批量操作

### 第四阶段：高级特性与会员系统（2 周）

1. 讯飞 OCR 集成
2. 云端存储集成
3. 会员权益系统
4. 隐私箱功能
5. 主题皮肤

### 第五阶段：测试与发布（1 周）

1. 功能测试与修复
2. 性能优化
3. 打包上架

## 13. 参考资料

[^1]: [Flutter 官方文档](https://flutter.dev)
[^2]: [RapidOCR 仓库](https://github.com/RapidAI/RapidOCR)
[^3]: [Riverpod 状态管理](https://riverpod.dev)
[^4]: [GoRouter 路由管理](https://gorouter.dev)
