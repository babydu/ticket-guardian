# 票夹管家 - 开发指南

## 开发环境设置

### 前置要求

- Flutter SDK 3.24.0 或更高版本
- Dart SDK 3.11 或更高版本
- Android Studio / VS Code
- Android SDK (用于 Android 构建)
- Xcode (用于 iOS 构建，仅 macOS)

### 安装步骤

1. 克隆项目
```bash
git clone https://github.com/babydu/ticket-guardian.git
cd ticket-guardian
```

2. 安装依赖
```bash
flutter pub get
```

3. 运行代码分析
```bash
flutter analyze
```

4. 运行应用
```bash
flutter run
```

## 分支管理

- `main` - 生产环境分支
- `develop` - 开发分支
- `feature/xxx` - 功能分支
- `fix/xxx` - 修复分支

## 代码规范

### 命名规范

- 类名：`PascalCase`
- 方法名/变量名：`camelCase`
- 常量：`SCREAMING_SNAKE_CASE`
- 文件名：`snake_case.dart`

### 提交规范

使用以下前缀：
- `feat:` 新功能
- `fix:` Bug 修复
- `docs:` 文档更新
- `style:` 代码格式（不影响功能）
- `refactor:` 代码重构
- `test:` 测试相关
- `chore:` 构建/工具链更新

示例：
```
feat: 添加隐私箱密码保护功能
fix: 修复票据列表滑动卡顿问题
```

## 构建

### Android

```bash
# Debug 构建
flutter build apk --debug

# Release 构建
flutter build apk --release

# 分析 APK
flutter analyze
```

### iOS

```bash
# 模拟器构建
flutter build ios --simulator --no-codesign

# 真机构建（需要签名）
flutter build ios --release
```

## 测试

```bash
# 运行所有测试
flutter test

# 运行特定测试文件
flutter test test/widget_test.dart

# 生成覆盖率报告
flutter test --coverage
```

## 项目结构

```
lib/
├── main.dart           # 应用入口
├── app.dart           # 应用配置
├── core/               # 核心模块
│   ├── constants/      # 常量定义
│   ├── theme/         # 主题配置
│   ├── router/         # 路由配置
│   └── providers/      # 依赖注入
├── data/               # 数据层
│   ├── database/       # 数据库
│   ├── models/         # 数据模型
│   ├── repositories/  # 数据仓库
│   └── services/       # 业务服务
├── features/            # 功能模块
│   ├── home/          # 首页
│   ├── auth/          # 认证
│   ├── ticket/        # 票据管理
│   └── ...
└── shared/            # 共享组件
    └── widgets/        # 通用组件
```

## 许可证

本项目仅用于学习交流。
