class TagModel {
  final String id;
  final String name;
  final int usageCount;
  final String userId;

  const TagModel({
    required this.id,
    required this.name,
    this.usageCount = 0,
    required this.userId,
  });

  TagModel copyWith({
    String? id,
    String? name,
    int? usageCount,
    String? userId,
  }) {
    return TagModel(
      id: id ?? this.id,
      name: name ?? this.name,
      usageCount: usageCount ?? this.usageCount,
      userId: userId ?? this.userId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'usage_count': usageCount,
      'user_id': userId,
    };
  }

  factory TagModel.fromMap(Map<String, dynamic> map) {
    return TagModel(
      id: map['id'] as String,
      name: map['name'] as String,
      usageCount: map['usage_count'] as int? ?? 0,
      userId: map['user_id'] as String,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TagModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
