import 'image_model.dart';
import 'tag_model.dart';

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

  const TicketModel({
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

  TicketModel copyWith({
    String? id,
    String? title,
    String? ocrText,
    String? collectionId,
    String? location,
    double? latitude,
    double? longitude,
    String? remark,
    DateTime? createTime,
    DateTime? expireDate,
    bool? isPrivate,
    DateTime? lastModifyTime,
    List<TicketImageModel>? images,
    List<TagModel>? tags,
  }) {
    return TicketModel(
      id: id ?? this.id,
      title: title ?? this.title,
      ocrText: ocrText ?? this.ocrText,
      collectionId: collectionId ?? this.collectionId,
      location: location ?? this.location,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      remark: remark ?? this.remark,
      createTime: createTime ?? this.createTime,
      expireDate: expireDate ?? this.expireDate,
      isPrivate: isPrivate ?? this.isPrivate,
      lastModifyTime: lastModifyTime ?? this.lastModifyTime,
      images: images ?? this.images,
      tags: tags ?? this.tags,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'ocr_text': ocrText,
      'collection_id': collectionId,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'remark': remark,
      'create_time': createTime.millisecondsSinceEpoch,
      'expire_date': expireDate?.millisecondsSinceEpoch,
      'is_private': isPrivate ? 1 : 0,
      'last_modify_time': lastModifyTime.millisecondsSinceEpoch,
    };
  }

  factory TicketModel.fromMap(Map<String, dynamic> map, {
    List<TicketImageModel> images = const [],
    List<TagModel> tags = const [],
  }) {
    return TicketModel(
      id: map['id'] as String,
      title: map['title'] as String,
      ocrText: map['ocr_text'] as String?,
      collectionId: map['collection_id'] as String?,
      location: map['location'] as String?,
      latitude: map['latitude'] as double?,
      longitude: map['longitude'] as double?,
      remark: map['remark'] as String?,
      createTime: DateTime.fromMillisecondsSinceEpoch(map['create_time'] as int),
      expireDate: map['expire_date'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['expire_date'] as int)
          : null,
      isPrivate: (map['is_private'] as int? ?? 0) == 1,
      lastModifyTime: DateTime.fromMillisecondsSinceEpoch(
        map['last_modify_time'] as int,
      ),
      images: images,
      tags: tags,
    );
  }

  Map<String, dynamic> toJson() {
    return {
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
      'tags': tags.map((e) => e.toMap()).toList(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TicketModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
