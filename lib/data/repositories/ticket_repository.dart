import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/ticket_model.dart';
import '../models/image_model.dart';
import '../models/tag_model.dart';

class TicketRepository {
  final DatabaseHelper _databaseHelper;

  TicketRepository(this._databaseHelper);

  Future<List<TicketModel>> getTicketList({
    int? limit,
    int? offset,
    String? collectionId,
    String? tagId,
    String? keyword,
    bool includePrivate = true,
  }) async {
    final db = await _databaseHelper.database;

    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (collectionId != null) {
      whereClause += 't.collection_id = ?';
      whereArgs.add(collectionId);
    }

    if (keyword != null && keyword.isNotEmpty) {
      if (whereClause.isNotEmpty) whereClause += ' AND ';
      whereClause += '(t.title LIKE ? OR t.ocr_text LIKE ? OR t.location LIKE ?)';
      whereArgs.add('%$keyword%');
      whereArgs.add('%$keyword%');
      whereArgs.add('%$keyword%');
    }

    if (!includePrivate) {
      if (whereClause.isNotEmpty) whereClause += ' AND ';
      whereClause += 't.is_private = 0';
    }

    String sql = 'SELECT t.* FROM tickets t';

    if (tagId != null) {
      sql += ' INNER JOIN ticket_tags tt ON t.id = tt.ticket_id';
      if (whereClause.isNotEmpty) whereClause += ' AND ';
      whereClause += 'tt.tag_id = ?';
      whereArgs.add(tagId);
    }

    if (whereClause.isNotEmpty) {
      sql += ' WHERE $whereClause';
    }

    sql += ' ORDER BY t.create_time DESC';

    if (limit != null) {
      sql += ' LIMIT ?';
      whereArgs.add(limit);
      if (offset != null) {
        sql += ' OFFSET ?';
        whereArgs.add(offset);
      }
    }

    final results = await db.rawQuery(sql, whereArgs);

    List<TicketModel> tickets = [];
    for (final row in results) {
      final images = await getImagesByTicketId(row['id'] as String);
      final tags = await getTagsByTicketId(row['id'] as String);
      tickets.add(TicketModel.fromMap(row, images: images, tags: tags));
    }

    return tickets;
  }

  Future<TicketModel?> getTicketById(String id) async {
    final db = await _databaseHelper.database;
    final results = await db.query(
      'tickets',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (results.isEmpty) return null;

    final images = await getImagesByTicketId(id);
    final tags = await getTagsByTicketId(id);

    return TicketModel.fromMap(results.first, images: images, tags: tags);
  }

  Future<List<TicketImageModel>> getImagesByTicketId(String ticketId) async {
    final db = await _databaseHelper.database;
    final results = await db.query(
      'images',
      where: 'ticket_id = ?',
      whereArgs: [ticketId],
      orderBy: 'sort_order ASC',
    );
    return results.map((row) => TicketImageModel.fromMap(row)).toList();
  }

  Future<List<TagModel>> getTagsByTicketId(String ticketId) async {
    final db = await _databaseHelper.database;
    final results = await db.rawQuery('''
      SELECT t.* FROM tags t
      INNER JOIN ticket_tags tt ON t.id = tt.tag_id
      WHERE tt.ticket_id = ?
    ''', [ticketId]);
    return results.map((row) => TagModel.fromMap(row)).toList();
  }

  Future<void> saveTicket(TicketModel ticket) async {
    final db = await _databaseHelper.database;

    await db.insert(
      'tickets',
      ticket.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    if (ticket.collectionId != null) {
      await db.rawUpdate('''
        UPDATE collections SET ticket_count = ticket_count + 1
        WHERE id = ?
      ''', [ticket.collectionId]);
    }
  }

  Future<void> updateTicket(TicketModel ticket) async {
    final db = await _databaseHelper.database;
    await db.update(
      'tickets',
      ticket.toMap(),
      where: 'id = ?',
      whereArgs: [ticket.id],
    );
  }

  Future<void> deleteTicket(String id) async {
    final db = await _databaseHelper.database;

    final ticket = await getTicketById(id);
    if (ticket == null) return;

    final trashItem = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'ticket_id': id,
      'ticket_snapshot': json.encode(ticket.toJson()),
      'delete_time': DateTime.now().millisecondsSinceEpoch,
    };
    await db.insert('trash_items', trashItem);

    await db.delete(
      'tickets',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> addTagToTicket(String ticketId, String tagId) async {
    final db = await _databaseHelper.database;
    await db.insert(
      'ticket_tags',
      {'ticket_id': ticketId, 'tag_id': tagId},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    await db.rawUpdate('''
      UPDATE tags SET usage_count = usage_count + 1 WHERE id = ?
    ''', [tagId]);
  }

  Future<void> removeTagFromTicket(String ticketId, String tagId) async {
    final db = await _databaseHelper.database;
    await db.delete(
      'ticket_tags',
      where: 'ticket_id = ? AND tag_id = ?',
      whereArgs: [ticketId, tagId],
    );
    await db.rawUpdate('''
      UPDATE tags SET usage_count = usage_count - 1 WHERE id = ? AND usage_count > 0
    ''', [tagId]);
  }

  Future<int> getTicketCount({bool includePrivate = true}) async {
    final db = await _databaseHelper.database;
    String sql = 'SELECT COUNT(*) as count FROM tickets';
    if (!includePrivate) {
      sql += ' WHERE is_private = 0';
    }
    final result = await db.rawQuery(sql);
    return result.first['count'] as int? ?? 0;
  }

  Future<void> saveImage(TicketImageModel image) async {
    final db = await _databaseHelper.database;
    await db.insert(
      'images',
      image.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteImage(String imageId) async {
    final db = await _databaseHelper.database;
    await db.delete(
      'images',
      where: 'id = ?',
      whereArgs: [imageId],
    );
  }

  Future<void> updateImageOrder(String ticketId, List<String> imageIds) async {
    final db = await _databaseHelper.database;
    for (int i = 0; i < imageIds.length; i++) {
      await db.update(
        'images',
        {'sort_order': i},
        where: 'id = ? AND ticket_id = ?',
        whereArgs: [imageIds[i], ticketId],
      );
    }
  }
}
