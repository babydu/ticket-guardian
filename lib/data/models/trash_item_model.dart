import 'dart:convert';

class TrashItemModel {
  final String id;
  final String ticketId;
  final String ticketSnapshot;
  final DateTime deleteTime;

  const TrashItemModel({
    required this.id,
    required this.ticketId,
    required this.ticketSnapshot,
    required this.deleteTime,
  });

  bool get isExpired {
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));
    return deleteTime.isBefore(thirtyDaysAgo);
  }

  int get daysUntilPermanentDelete {
    final expireDate = deleteTime.add(const Duration(days: 30));
    final remaining = expireDate.difference(DateTime.now()).inDays;
    return remaining > 0 ? remaining : 0;
  }

  Map<String, dynamic> get ticketData {
    try {
      return json.decode(ticketSnapshot) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  TrashItemModel copyWith({
    String? id,
    String? ticketId,
    String? ticketSnapshot,
    DateTime? deleteTime,
  }) {
    return TrashItemModel(
      id: id ?? this.id,
      ticketId: ticketId ?? this.ticketId,
      ticketSnapshot: ticketSnapshot ?? this.ticketSnapshot,
      deleteTime: deleteTime ?? this.deleteTime,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ticket_id': ticketId,
      'ticket_snapshot': ticketSnapshot,
      'delete_time': deleteTime.millisecondsSinceEpoch,
    };
  }

  factory TrashItemModel.fromMap(Map<String, dynamic> map) {
    return TrashItemModel(
      id: map['id'] as String,
      ticketId: map['ticket_id'] as String,
      ticketSnapshot: map['ticket_snapshot'] as String,
      deleteTime: DateTime.fromMillisecondsSinceEpoch(map['delete_time'] as int),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TrashItemModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
