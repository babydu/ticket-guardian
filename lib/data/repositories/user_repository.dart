import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/user_model.dart';

class UserRepository {
  final DatabaseHelper _databaseHelper;

  UserRepository(this._databaseHelper);

  Future<UserModel?> getCurrentUser() async {
    final db = await _databaseHelper.database;
    final results = await db.query('users', limit: 1);
    if (results.isEmpty) return null;
    return UserModel.fromMap(results.first);
  }

  Future<UserModel?> getUserById(String id) async {
    final db = await _databaseHelper.database;
    final results = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return UserModel.fromMap(results.first);
  }

  Future<UserModel?> getUserByPhone(String phoneNumber) async {
    final db = await _databaseHelper.database;
    final results = await db.query(
      'users',
      where: 'phone_number = ?',
      whereArgs: [phoneNumber],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return UserModel.fromMap(results.first);
  }

  Future<void> saveUser(UserModel user) async {
    final db = await _databaseHelper.database;
    await db.insert(
      'users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateUser(UserModel user) async {
    final db = await _databaseHelper.database;
    await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<void> updateStorageUsage(String userId, int storageUsed) async {
    final db = await _databaseHelper.database;
    await db.update(
      'users',
      {'storage_used': storageUsed},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<void> updateTheme(String userId, String theme) async {
    final db = await _databaseHelper.database;
    await db.update(
      'users',
      {'theme': theme},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<void> updateOcrMode(String userId, String ocrMode) async {
    final db = await _databaseHelper.database;
    await db.update(
      'users',
      {'ocr_mode': ocrMode},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<void> updateCloudBackup(String userId, bool enabled) async {
    final db = await _databaseHelper.database;
    await db.update(
      'users',
      {'cloud_backup_enabled': enabled ? 1 : 0},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<void> deleteUser(String id) async {
    final db = await _databaseHelper.database;
    await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
