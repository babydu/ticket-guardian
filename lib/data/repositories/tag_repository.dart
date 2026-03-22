import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/tag_model.dart';

class TagRepository {
  final DatabaseHelper _databaseHelper;

  TagRepository(this._databaseHelper);

  Future<List<TagModel>> getTagList(String userId) async {
    final db = await _databaseHelper.database;
    final results = await db.query(
      'tags',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'usage_count DESC, name ASC',
    );
    return results.map((row) => TagModel.fromMap(row)).toList();
  }

  Future<TagModel?> getTagById(String id) async {
    final db = await _databaseHelper.database;
    final results = await db.query(
      'tags',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return TagModel.fromMap(results.first);
  }

  Future<TagModel?> getTagByName(String name, String userId) async {
    final db = await _databaseHelper.database;
    final results = await db.query(
      'tags',
      where: 'name = ? AND user_id = ?',
      whereArgs: [name, userId],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return TagModel.fromMap(results.first);
  }

  Future<void> createTag(TagModel tag) async {
    final db = await _databaseHelper.database;
    await db.insert(
      'tags',
      tag.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateTag(TagModel tag) async {
    final db = await _databaseHelper.database;
    await db.update(
      'tags',
      tag.toMap(),
      where: 'id = ?',
      whereArgs: [tag.id],
    );
  }

  Future<void> deleteTag(String id) async {
    final db = await _databaseHelper.database;
    await db.delete(
      'tags',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> mergeTags(String sourceTagId, String targetTagId) async {
    final db = await _databaseHelper.database;

    await db.rawUpdate('''
      UPDATE ticket_tags SET tag_id = ? WHERE tag_id = ?
    ''', [targetTagId, sourceTagId]);

    await db.rawUpdate('''
      UPDATE tags SET usage_count = usage_count + (
        SELECT usage_count FROM tags WHERE id = ?
      ) WHERE id = ?
    ''', [sourceTagId, targetTagId]);

    await deleteTag(sourceTagId);
  }

  Future<int> getTagUsageCount(String tagId) async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery('''
      SELECT COUNT(*) as count FROM ticket_tags WHERE tag_id = ?
    ''', [tagId]);
    return result.first['count'] as int? ?? 0;
  }

  Future<List<TagModel>> searchTags(String query, String userId) async {
    final db = await _databaseHelper.database;
    final results = await db.query(
      'tags',
      where: 'user_id = ? AND name LIKE ?',
      whereArgs: [userId, '%$query%'],
      orderBy: 'usage_count DESC',
    );
    return results.map((row) => TagModel.fromMap(row)).toList();
  }
}
