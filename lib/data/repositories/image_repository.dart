import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/image_model.dart';

class ImageRepository {
  final DatabaseHelper _databaseHelper;

  ImageRepository(this._databaseHelper);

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

  Future<TicketImageModel?> getImageById(String id) async {
    final db = await _databaseHelper.database;
    final results = await db.query(
      'images',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return TicketImageModel.fromMap(results.first);
  }

  Future<void> saveImage(TicketImageModel image) async {
    final db = await _databaseHelper.database;
    await db.insert(
      'images',
      image.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateImage(TicketImageModel image) async {
    final db = await _databaseHelper.database;
    await db.update(
      'images',
      image.toMap(),
      where: 'id = ?',
      whereArgs: [image.id],
    );
  }

  Future<void> deleteImage(String id) async {
    final db = await _databaseHelper.database;
    await db.delete(
      'images',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteImagesByTicketId(String ticketId) async {
    final db = await _databaseHelper.database;
    await db.delete(
      'images',
      where: 'ticket_id = ?',
      whereArgs: [ticketId],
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

  Future<void> markImageAsBackedUp(String id, String remoteUrl) async {
    final db = await _databaseHelper.database;
    await db.update(
      'images',
      {'is_backed_up': 1, 'remote_url': remoteUrl},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<TicketImageModel>> getUnbackedUpImages() async {
    final db = await _databaseHelper.database;
    final results = await db.query(
      'images',
      where: 'is_backed_up = 0',
    );
    return results.map((row) => TicketImageModel.fromMap(row)).toList();
  }

  Future<int> getImageCount() async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM images');
    return result.first['count'] as int? ?? 0;
  }
}
