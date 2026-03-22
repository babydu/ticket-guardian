import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/collection_model.dart';

class CollectionRepository {
  final DatabaseHelper _databaseHelper;

  CollectionRepository(this._databaseHelper);

  Future<List<CollectionModel>> getCollectionList(String userId) async {
    final db = await _databaseHelper.database;
    final results = await db.query(
      'collections',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'create_time DESC',
    );

    List<CollectionModel> collections = [];
    for (final row in results) {
      final ticketCount = await _getTicketCount(row['id'] as String);
      collections.add(CollectionModel.fromMap(row).copyWith(
        ticketCount: ticketCount,
      ));
    }

    return collections;
  }

  Future<int> _getTicketCount(String collectionId) async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery('''
      SELECT COUNT(*) as count FROM tickets WHERE collection_id = ?
    ''', [collectionId]);
    return result.first['count'] as int? ?? 0;
  }

  Future<CollectionModel?> getCollectionById(String id) async {
    final db = await _databaseHelper.database;
    final results = await db.query(
      'collections',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (results.isEmpty) return null;

    final ticketCount = await _getTicketCount(id);
    return CollectionModel.fromMap(results.first).copyWith(
      ticketCount: ticketCount,
    );
  }

  Future<void> createCollection(CollectionModel collection) async {
    final db = await _databaseHelper.database;
    await db.insert(
      'collections',
      collection.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateCollection(CollectionModel collection) async {
    final db = await _databaseHelper.database;
    await db.update(
      'collections',
      collection.toMap(),
      where: 'id = ?',
      whereArgs: [collection.id],
    );
  }

  Future<void> deleteCollection(String id) async {
    final db = await _databaseHelper.database;

    await db.update(
      'tickets',
      {'collection_id': null},
      where: 'collection_id = ?',
      whereArgs: [id],
    );

    await db.delete(
      'collections',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateCoverImage(String collectionId, String? imageId) async {
    final db = await _databaseHelper.database;
    await db.update(
      'collections',
      {'cover_image_id': imageId},
      where: 'id = ?',
      whereArgs: [collectionId],
    );
  }

  Future<int> getCollectionCount(String userId) async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery('''
      SELECT COUNT(*) as count FROM collections WHERE user_id = ?
    ''', [userId]);
    return result.first['count'] as int? ?? 0;
  }
}
