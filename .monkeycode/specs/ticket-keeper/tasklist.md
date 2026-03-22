# 票夹管家 - 第一阶段实施计划

## 阶段目标

搭建应用骨架，实现用户登录、数据模型、首页布局及折叠菜单。

## 任务列表

- [ ] 1. 创建 Flutter 项目并配置依赖
  - 使用 flutter create 命令创建项目
  - 配置 pubspec.yaml 添加依赖：
    - flutter_riverpod (状态管理)
    - go_router (路由管理)
    - sqflite (本地数据库)
    - path_provider (路径获取)
    - image_picker (媒体选择)
    - cached_network_image (图片缓存)
    - flutter_svg (SVG 支持)
    - intl (国际化)
  - 配置项目目录结构（core/data/features/shared）
  - 配置 iOS/Android 最低版本

- [ ] 2. 实现核心常量与主题
  - [ ] 2.1 创建颜色常量 (app_colors.dart)
    - 主色调：#2563EB (蓝色)
    - 强调色：#10B981 (绿色)
    - 背景色：#FFFFFF / #1F2937 (浅色/深色)
    - 文字色：#111827 / #F9FAFB
    - 错误色：#EF4444
    - 警告色：#F59E0B
  - [ ] 2.2 创建字体常量 (app_typography.dart)
    - 标题字体大小：24sp/20sp/18sp
    - 正文字体大小：16sp/14sp
    - 字体粗细定义
  - [ ] 2.3 创建间距常量 (app_spacing.dart)
    - xs: 4px, sm: 8px, md: 16px, lg: 24px, xl: 32px
  - [ ] 2.4 创建浅色主题 (app_theme.dart)
  - [ ] 2.5 创建深色主题 (dark_theme.dart)

- [ ] 3. 实现数据模型
  - [ ] 3.1 创建用户模型 (user_model.dart)
    - id, phoneNumber, memberLevel, storageUsed, storageTotal
    - ocrMode, cloudBackupEnabled, theme, createdAt, trialExpiresAt
  - [ ] 3.2 创建票据模型 (ticket_model.dart)
    - id, title, ocrText, collectionId, location, latitude, longitude
    - remark, createTime, expireDate, isPrivate, lastModifyTime
  - [ ] 3.3 创建图片模型 (image_model.dart)
    - id, ticketId, localPath, thumbnailPath, remoteUrl, sortOrder, isBackedUp
  - [ ] 3.4 创建标签模型 (tag_model.dart)
    - id, name, usageCount, userId
  - [ ] 3.5 创建合集模型 (collection_model.dart)
    - id, name, userId, coverImageId, createTime
  - [ ] 3.6 创建回收站项模型 (trash_item_model.dart)
    - id, ticketId, ticketSnapshot, deleteTime
  - [ ] 3.7 创建操作日志模型 (operation_log_model.dart)
    - id, ticketId, operationType, operateTime, userId, remark

- [ ] 4. 实现数据库层
  - [ ] 4.1 创建数据库帮助类 (database_helper.dart)
    - 单例模式
    - 数据库版本管理
    - 表创建与升级逻辑
  - [ ] 4.2 创建用户表 (user_table.dart)
    - SQL 建表语句
    - 映射到 UserModel
  - [ ] 4.3 创建票据表 (ticket_table.dart)
    - SQL 建表语句
    - 映射到 TicketModel
    - 创建索引：create_time, collection_id
  - [ ] 4.4 创建图片表 (image_table.dart)
    - SQL 建表语句
    - 映射到 ImageModel
  - [ ] 4.5 创建标签表 (tag_table.dart)
    - SQL 建表语句
    - 映射到 TagModel
  - [ ] 4.6 创建票据-标签关联表 (ticket_tag_table.dart)
    - SQL 建表语句
  - [ ] 4.7 创建合集表 (collection_table.dart)
    - SQL 建表语句
    - 映射到 CollectionModel
  - [ ] 4.8 创建回收站表 (trash_table.dart)
    - SQL 建表语句
    - 映射到 TrashItemModel
  - [ ] 4.9 创建操作日志表 (operation_log_table.dart)
    - SQL 建表语句
    - 映射到 OperationLogModel

- [ ] 5. 实现 Repository 层
  - [ ] 5.1 创建基础 Repository 接口
  - [ ] 5.2 实现用户仓库 (user_repository.dart)
    - getCurrentUser(), saveUser(), updateUser()
  - [ ] 5.3 实现票据仓库 (ticket_repository.dart)
    - getTicketList(), getTicketById(), saveTicket(), deleteTicket()
    - getTicketsByCollection(), getTicketsByTag()
  - [ ] 5.4 实现图片仓库 (image_repository.dart)
    - saveImage(), getImagesByTicketId(), deleteImage()
  - [ ] 5.5 实现标签仓库 (tag_repository.dart)
    - getTagList(), createTag(), updateTag(), deleteTag(), mergeTags()
  - [ ] 5.6 实现合集仓库 (collection_repository.dart)
    - getCollectionList(), createCollection(), updateCollection(), deleteCollection()

- [ ] 6. 实现 Service 层
  - [ ] 6.1 创建服务接口基类
  - [ ] 6.2 实现认证服务 (auth_service.dart)
    - sendSmsCode() - 模拟发送验证码（实际使用 MonkeyCode 组件）
    - verifySmsCode() - 验证登录
    - getCurrentUser()
    - logout()
    - guestToUser() - 游客转正式用户
  - [ ] 6.3 实现会员服务 (member_service.dart)
    - getMemberBenefits() - 获取会员权益
    - checkStorageQuota() - 检查存储配额
    - checkTicketQuota() - 检查票据数量配额

- [ ] 7. 配置路由
  - [ ] 7.1 配置 go_router (app_router.dart)
    - 首页 (/), 登录 (/login), 搜索 (/search)
    - 票据详情 (/ticket/:id), 票据编辑 (/ticket/:id/edit, /ticket/new)
    - 个人中心 (/profile), 设置 (/settings), 会员中心 (/member)
    - 回收站 (/trash), 标签管理 (/tags), 合集管理 (/collections)
    - 备份恢复 (/backup), 帮助反馈 (/help)
  - [ ] 7.2 创建页面路由常量

- [ ] 8. 实现登录页面
  - [ ] 8.1 创建登录页面 UI (login_page.dart)
    - 手机号输入框（国际区号 +86）
    - 验证码输入框
    - 获取验证码按钮（60 秒倒计时）
    - 登录按钮
    - 游客模式入口
  - [ ] 8.2 创建 Auth Provider (auth_provider.dart)
    - 登录状态管理
    - 验证码发送与验证逻辑
  - [ ] 8.3 集成 MonkeyCode 短信验证码组件（占位实现）

- [ ] 9. 实现首页布局
  - [ ] 9.1 创建首页 UI (home_page.dart)
    - 自定义顶部栏（头像 + 应用名 + 菜单图标）
    - 搜索栏
    - 快速上传卡片（拍照/相册按钮）
    - 快速筛选下拉菜单
    - 票据列表（虚拟滚动）
  - [ ] 9.2 创建首页 Provider (home_provider.dart)
    - 票据列表状态
    - 筛选条件状态
    - 下拉刷新/上拉加载逻辑
  - [ ] 9.3 创建顶部栏组件 (app_bar_widget.dart)
  - [ ] 9.4 创建搜索栏组件 (search_bar_widget.dart)
  - [ ] 9.5 创建上传卡片组件 (upload_card_widget.dart)
  - [ ] 9.6 创建筛选下拉组件 (filter_dropdown_widget.dart)
  - [ ] 9.7 创建票据网格组件 (ticket_grid_widget.dart)
    - 网格/列表切换
    - 虚拟滚动
    - 图片懒加载

- [ ] 10. 实现折叠菜单
  - [ ] 10.1 创建 Drawer 菜单组件
  - [ ] 10.2 菜单项：
    - 回收站（带数量角标）
    - 标签管理
    - 合集管理
    - 数据备份与恢复
    - 设置
    - 会员中心
    - 帮助反馈
  - [ ] 10.3 菜单项图标与样式

- [ ] 11. 实现个人中心页
  - [ ] 11.1 创建个人中心页面 UI (profile_page.dart)
    - 用户头像与手机号
    - 会员等级标签（免费版/专业版 + 试用标识）
    - 存储用量条（已用/总量，可视化进度条）
    - 功能列表：账户设置、会员中心、数据统计、退出登录
  - [ ] 11.2 创建存储用量组件 (storage_usage_widget.dart)
  - [ ] 11.3 创建个人中心 Provider
    - 用户信息加载
    - 存储用量计算
    - 退出登录逻辑

- [ ] 12. 实现搜索页
  - [ ] 12.1 创建搜索页 UI (search_page.dart)
    - 搜索框（实时搜索 + 确认按钮）
    - 筛选条件（标签/合集/日期范围）
    - 排序选项（时间倒序/正序、相关度）
    - 搜索结果列表
  - [ ] 12.2 创建搜索页 Provider (search_provider.dart)
    - 搜索关键字状态
    - 筛选条件状态
    - 搜索结果状态
    - 分页加载

- [ ] 13. 实现设置页基础框架
  - [ ] 13.1 创建设置页 UI (settings_page.dart)
  - [ ] 13.2 设置项：
    - 主题设置（浅色/深色/跟随系统）
    - OCR 模式（本地优先/云端优先）
    - 云端备份开关
    - 隐私政策
    - 关于我们
    - 版本信息

- [ ] 14. 实现空状态与共享组件
  - [ ] 14.1 创建加载中组件 (loading_widget.dart)
  - [ ] 14.2 创建错误组件 (error_widget.dart)
  - [ ] 14.3 创建空状态组件 (empty_state_widget.dart)
    - 图标 + 文字 + 可选操作按钮
  - [ ] 14.4 创建确认对话框组件 (confirm_dialog_widget.dart)

- [ ] 15. 创建主入口文件
  - [ ] 15.1 创建 app.dart
    - MaterialApp 配置
    - 主题配置
    - 路由配置
    - ProviderScope 配置
  - [ ] 15.2 更新 main.dart
    - 数据库初始化
    - 应用启动

- [ ] 16. 检查点 - 运行验证
  - 运行 flutter analyze 检查代码质量
  - 运行 flutter build apk --debug 验证编译
  - 验证首页可正常加载
  - 验证登录流程可正常跳转
