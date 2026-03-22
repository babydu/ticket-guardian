import 'dart:async';
import 'backup_service.dart';

class BackupServiceImpl implements BackupService {
  final _exportProgressController = StreamController<double>.broadcast();
  final _importProgressController = StreamController<double>.broadcast();

  @override
  Stream<double> getExportProgress() => _exportProgressController.stream;

  @override
  Stream<double> getImportProgress() => _importProgressController.stream;

  @override
  Future<String> exportData(ExportOptions options) async {
    _exportProgressController.add(0);
    await Future.delayed(const Duration(milliseconds: 500));
    _exportProgressController.add(0.5);
    await Future.delayed(const Duration(milliseconds: 300));
    _exportProgressController.add(1.0);
    return '/path/to/backup.zip';
  }

  @override
  Future<ImportResult> importData(String zipPath) async {
    _importProgressController.add(0);
    await Future.delayed(const Duration(seconds: 1));
    _importProgressController.add(0.5);
    await Future.delayed(const Duration(seconds: 1));
    _importProgressController.add(1.0);
    return ImportResult(
      importedCount: 0,
      skippedCount: 0,
      conflictCount: 0,
      errors: [],
    );
  }

  @override
  Future<void> resolveConflict(
    String ticketId,
    ConflictResolution resolution,
  ) async {
    switch (resolution) {
      case ConflictResolution.overwrite:
        break;
      case ConflictResolution.skip:
        break;
      case ConflictResolution.rename:
        break;
    }
  }

  @override
  Future<void> autoBackup() async {
    final options = const ExportOptions(
      scope: ExportScope.all,
      includeOriginalImages: false,
      includeThumbnails: true,
    );
    await exportData(options);
  }
}
