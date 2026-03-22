class CollectionModel {
  final String id;
  final String name;
  final String userId;
  final String? coverImageId;
  final DateTime createTime;
  final int ticketCount;

  const CollectionModel({
    required this.id,
    required this.name,
    required this.userId,
    this.coverImageId,
    required this.createTime,
    this.ticketCount = 0,
  });

  CollectionModel copyWith({
    String? id,
    String? name,
    String? userId,
    String? coverImageId,
    DateTime? createTime,
    int? ticketCount,
  }) {
    return CollectionModel(
      id: id ?? this.id,
      name: name ?? this.name,
      userId: userId ?? this.userId,
      coverImageId: coverImageId ?? this.coverImageId,
      createTime: createTime ?? this.createTime,
      ticketCount: ticketCount ?? this.ticketCount,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'user_id': userId,
      'cover_image_id': coverImageId,
      'create_time': createTime.millisecondsSinceEpoch,
      'ticket_count': ticketCount,
    };
  }

  factory CollectionModel.fromMap(Map<String, dynamic> map) {
    return CollectionModel(
      id: map['id'] as String,
      name: map['name'] as String,
      userId: map['user_id'] as String,
      coverImageId: map['cover_image_id'] as String?,
      createTime: DateTime.fromMillisecondsSinceEpoch(map['create_time'] as int),
      ticketCount: map['ticket_count'] as int? ?? 0,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CollectionModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
