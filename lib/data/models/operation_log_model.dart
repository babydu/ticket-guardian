enum OperationType {
  delete,
  restore,
  backup,
  permanentDelete,
}

class OperationLogModel {
  final String id;
  final String ticketId;
  final OperationType operationType;
  final DateTime operateTime;
  final String? userId;
  final String? remark;

  const OperationLogModel({
    required this.id,
    required this.ticketId,
    required this.operationType,
    required this.operateTime,
    this.userId,
    this.remark,
  });

  String get operationTypeString {
    switch (operationType) {
      case OperationType.delete:
        return 'delete';
      case OperationType.restore:
        return 'restore';
      case OperationType.backup:
        return 'backup';
      case OperationType.permanentDelete:
        return 'permanent_delete';
    }
  }

  static OperationType operationTypeFromString(String type) {
    switch (type) {
      case 'delete':
        return OperationType.delete;
      case 'restore':
        return OperationType.restore;
      case 'backup':
        return OperationType.backup;
      case 'permanent_delete':
        return OperationType.permanentDelete;
      default:
        return OperationType.delete;
    }
  }

  OperationLogModel copyWith({
    String? id,
    String? ticketId,
    OperationType? operationType,
    DateTime? operateTime,
    String? userId,
    String? remark,
  }) {
    return OperationLogModel(
      id: id ?? this.id,
      ticketId: ticketId ?? this.ticketId,
      operationType: operationType ?? this.operationType,
      operateTime: operateTime ?? this.operateTime,
      userId: userId ?? this.userId,
      remark: remark ?? this.remark,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ticket_id': ticketId,
      'operation_type': operationTypeString,
      'operate_time': operateTime.millisecondsSinceEpoch,
      'user_id': userId,
      'remark': remark,
    };
  }

  factory OperationLogModel.fromMap(Map<String, dynamic> map) {
    return OperationLogModel(
      id: map['id'] as String,
      ticketId: map['ticket_id'] as String,
      operationType: operationTypeFromString(map['operation_type'] as String),
      operateTime: DateTime.fromMillisecondsSinceEpoch(map['operate_time'] as int),
      userId: map['user_id'] as String?,
      remark: map['remark'] as String?,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OperationLogModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
