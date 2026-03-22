import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

enum ExportScope { all, byTag, byCollection }
enum ConflictResolution { overwrite, skip, rename }

class ExportOptions {
  final ExportScope scope;
  final String? tagId;
  final String? collectionId;
  final bool includeOriginalImages;
  final bool includeMetadata;
  final bool includeThumbnails;

  const ExportOptions({
    this.scope = ExportScope.all,
    this.tagId,
    this.collectionId,
    this.includeOriginalImages = true,
    this.includeMetadata = true,
    this.includeThumbnails = true,
  });
}

class ImportResult {
  final int importedCount;
  final int skippedCount;
  final int conflictCount;
  final List<String> errors;

  const ImportResult({
    required this.importedCount,
    required this.skippedCount,
    required this.conflictCount,
    this.errors = const [],
  });
}

class BackupManifest {
  final String version;
  final DateTime exportTime;
  final int ticketCount;
  final int imageCount;
  final String exportType;

  const BackupManifest({
    required this.version,
    required this.exportTime,
    required this.ticketCount,
    required this.imageCount,
    required this.exportType,
  });

  Map<String, dynamic> toMap() => {
        'version': version,
        'export_time': exportTime.toIso8601String(),
        'ticket_count': ticketCount,
        'image_count': imageCount,
        'export_type': exportType,
      };

  factory BackupManifest.fromMap(Map<String, dynamic> map) => BackupManifest(
        version: map['version'] as String,
        exportTime: DateTime.parse(map['export_time'] as String),
        ticketCount: map['ticket_count'] as int,
        imageCount: map['image_count'] as int,
        exportType: map['export_type'] as String,
      );
}

class TicketBackupData {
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
  final List<ImageBackupData> images;
  final List<String> tags;

  const TicketBackupData({
    required this.id,
    required this.title,
    this.ocrText,
    this.collectionId,
    this.location,
    this.latitude,
    this.longitude,
    this.remark,
    required this.createTime,
    this.expireDate,
    this.isPrivate = false,
    required this.lastModifyTime,
    this.images = const [],
    this.tags = const [],
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'ocr_text': ocrText,
        'collection_id': collectionId,
        'location': location,
        'latitude': latitude,
        'longitude': longitude,
        'remark': remark,
        'create_time': createTime.toIso8601String(),
        'expire_date': expireDate?.toIso8601String(),
        'is_private': isPrivate,
        'last_modify_time': lastModifyTime.toIso8601String(),
        'images': images.map((e) => e.toMap()).toList(),
        'tags': tags,
      };

  factory TicketBackupData.fromMap(Map<String, dynamic> map) => TicketBackupData(
        id: map['id'] as String,
        title: map['title'] as String,
        ocrText: map['ocr_text'] as String?,
        collectionId: map['collection_id'] as String?,
        location: map['location'] as String?,
        latitude: map['latitude'] as double?,
        longitude: map['longitude'] as double?,
        remark: map['remark'] as String?,
        createTime: DateTime.parse(map['create_time'] as String),
        expireDate: map['expire_date'] != null
            ? DateTime.parse(map['expire_date'] as String)
            : null,
        isPrivate: map['is_private'] as bool? ?? false,
        lastModifyTime: DateTime.parse(map['last_modify_time'] as String),
        images: (map['images'] as List<dynamic>?)
                ?.map((e) => ImageBackupData.fromMap(e as Map<String, dynamic>))
                .toList() ??
            [],
        tags: (map['tags'] as List<dynamic>?)?.cast<String>() ?? [],
      );
}

class ImageBackupData {
  final String id;
  final String localPath;
  final String? remoteUrl;
  final int sortOrder;

  const ImageBackupData({
    required this.id,
    required this.localPath,
    this.remoteUrl,
    this.sortOrder = 0,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'local_path': localPath,
        'remote_url': remoteUrl,
        'sort_order': sortOrder,
      };

  factory ImageBackupData.fromMap(Map<String, dynamic> map) => ImageBackupData(
        id: map['id'] as String,
        localPath: map['local_path'] as String,
        remoteUrl: map['remote_url'] as String?,
        sortOrder: map['sort_order'] as int? ?? 0,
      );
}

abstract class BackupService {
  Future<String> exportData(ExportOptions options);
  Future<ImportResult> importData(String zipPath);
  Future<void> resolveConflict(String ticketId, ConflictResolution resolution);
  Future<void> autoBackup();
  Stream<double> getExportProgress();
  Stream<double> getImportProgress();
}

class BackupException implements Exception {
  final String message;
  const BackupException(this.message);

  @override
  String toString() => 'BackupException: $message';
}

class ImportException implements Exception {
  final String message;
  const ImportException(this.message);

  @override
  String toString() => 'ImportException: $message';
}
