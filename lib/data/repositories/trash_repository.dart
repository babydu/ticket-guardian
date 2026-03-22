import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/trash_item_model.dart';

class TrashRepository {
  final DatabaseHelper _databaseHelper;

  TrashRepository(this._databaseHelper);

  Future<List<TrashItemModel>> getTrashItems() async {
    final db = await _databaseHelper.database;
    final results = await db.query(
      'trash_items',
      orderBy: 'delete_time DESC',
    );

    final items = <TrashItemModel>[];
    for (final row in results) {
      items.add(TrashItemModel.fromMap(row));
    }

    return items;
  }

  Future<TrashItemModel?> getTrashItemById(String id) async {
    final db = await _databaseHelper.database;
    final results = await db.query(
      'trash_items',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return TrashItemModel.fromMap(results.first);
  }

  Future<TrashItemModel?> getTrashItemByTicketId(String ticketId) async {
    final db = await _databaseHelper.database;
    final results = await db.query(
      'trash_items',
      where: 'ticket_id = ?',
      whereArgs: [ticketId],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return TrashItemModel.fromMap(results.first);
  }

  Future<void> saveTrashItem(TrashItemModel item) async {
    final db = await _databaseHelper.database;
    await db.insert(
      'trash_items',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteTrashItem(String id) async {
    final db = await _databaseHelper.database;
    await db.delete(
      'trash_items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteTrashItemByTicketId(String ticketId) async {
    final db = await _databaseHelper.database;
    await db.delete(
      'trash_items',
      where: 'ticket_id = ?',
      whereArgs: [ticketId],
    );
  }

  Future<int> getTrashItemCount() async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM trash_items',
    );
    return result.first['count'] as int? ?? 0;
  }

  Future<void> cleanupExpiredItems() async {
    final db = await _databaseHelper.database;
    final thirtyDaysAgo = DateTime.now()
        .subtract(const Duration(days: 30))
        .millisecondsSinceEpoch;

    await db.delete(
      'trash_items',
      where: 'delete_time < ?',
      whereArgs: [thirtyDaysAgo],
    );
  }

  Future<void> enforceMaxItems(int maxItems) async {
    final db = await _databaseHelper.database;
    final count = await getTrashItemCount();

    if (count > maxItems) {
      final result = await db.query(
        'trash_items',
        orderBy: 'delete_time ASC',
        limit: count - maxItems,
      );

      for (final row in result) {
        await deleteTrashItem(row['id'] as String);
      }
    }
  }
}
