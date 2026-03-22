class TicketImageModel {
  final String id;
  final String ticketId;
  final String localPath;
  final String thumbnailPath;
  final String? remoteUrl;
  final int sortOrder;
  final bool isBackedUp;

  const TicketImageModel({
    required this.id,
    required this.ticketId,
    required this.localPath,
    required this.thumbnailPath,
    this.remoteUrl,
    this.sortOrder = 0,
    this.isBackedUp = false,
  });

  TicketImageModel copyWith({
    String? id,
    String? ticketId,
    String? localPath,
    String? thumbnailPath,
    String? remoteUrl,
    int? sortOrder,
    bool? isBackedUp,
  }) {
    return TicketImageModel(
      id: id ?? this.id,
      ticketId: ticketId ?? this.ticketId,
      localPath: localPath ?? this.localPath,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      remoteUrl: remoteUrl ?? this.remoteUrl,
      sortOrder: sortOrder ?? this.sortOrder,
      isBackedUp: isBackedUp ?? this.isBackedUp,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ticket_id': ticketId,
      'local_path': localPath,
      'thumbnail_path': thumbnailPath,
      'remote_url': remoteUrl,
      'sort_order': sortOrder,
      'is_backed_up': isBackedUp ? 1 : 0,
    };
  }

  factory TicketImageModel.fromMap(Map<String, dynamic> map) {
    return TicketImageModel(
      id: map['id'] as String,
      ticketId: map['ticket_id'] as String,
      localPath: map['local_path'] as String,
      thumbnailPath: map['thumbnail_path'] as String,
      remoteUrl: map['remote_url'] as String?,
      sortOrder: map['sort_order'] as int? ?? 0,
      isBackedUp: (map['is_backed_up'] as int? ?? 0) == 1,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TicketImageModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
