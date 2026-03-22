import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/database/database_helper.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/repositories/ticket_repository.dart';
import '../../data/repositories/image_repository.dart';
import '../../data/repositories/tag_repository.dart';
import '../../data/repositories/collection_repository.dart';
import '../../data/repositories/trash_repository.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/member_service.dart';
import '../../data/services/ocr_service.dart';
import '../../data/services/mock_ocr_service.dart';
import '../../data/services/image_service.dart';
import '../../data/services/backup_service.dart';
import '../../data/services/backup_service_impl.dart';
import '../../data/services/privacy_box_service.dart';
import '../../data/services/theme_skin_service.dart';

final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper();
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  final dbHelper = ref.watch(databaseHelperProvider);
  return UserRepository(dbHelper);
});

final ticketRepositoryProvider = Provider<TicketRepository>((ref) {
  final dbHelper = ref.watch(databaseHelperProvider);
  return TicketRepository(dbHelper);
});

final imageRepositoryProvider = Provider<ImageRepository>((ref) {
  final dbHelper = ref.watch(databaseHelperProvider);
  return ImageRepository(dbHelper);
});

final tagRepositoryProvider = Provider<TagRepository>((ref) {
  final dbHelper = ref.watch(databaseHelperProvider);
  return TagRepository(dbHelper);
});

final collectionRepositoryProvider = Provider<CollectionRepository>((ref) {
  final dbHelper = ref.watch(databaseHelperProvider);
  return CollectionRepository(dbHelper);
});

final trashRepositoryProvider = Provider<TrashRepository>((ref) {
  final dbHelper = ref.watch(databaseHelperProvider);
  return TrashRepository(dbHelper);
});

final authServiceProvider = Provider<AuthService>((ref) {
  final userRepo = ref.watch(userRepositoryProvider);
  return AuthService(userRepo);
});

final memberServiceProvider = Provider<MemberService>((ref) {
  return MemberService();
});

final ocrServiceProvider = Provider<OCRService>((ref) {
  if (kDebugMode) {
    return MockOCRService();
  }
  return MockOCRService();
});

final cloudOcrServiceProvider = Provider<CloudOCRService>((ref) {
  return CloudOCRService();
});

final imageServiceProvider = Provider<ImageService>((ref) {
  return ImageServiceImpl();
});

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupServiceImpl();
});

final privacyBoxServiceProvider = Provider<PrivacyBoxService>((ref) {
  return PrivacyBoxServiceImpl();
});

final themeSkinServiceProvider = Provider<ThemeSkinService>((ref) {
  return ThemeSkinService();
});

abstract class CloudOCRService {
  Future<OCRResult> recognize(String imagePath);
}

class CloudOCRServiceImpl implements CloudOCRService {
  @override
  Future<OCRResult> recognize(String imagePath) async {
    return MockOCRService().recognize(imagePath);
  }
}
