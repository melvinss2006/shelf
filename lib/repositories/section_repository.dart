import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/section.dart';

class SectionRepository {
  final DatabaseHelper _databaseHelper =
      DatabaseHelper.instance;

  Future<int> insertSection(
      ShelfSection section) async {
    final db = await _databaseHelper.database;

    return db.insert(
      'sections',
      section.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<ShelfSection>> getAllSections() async {
    final db = await _databaseHelper.database;

    final maps = await db.query(
      'sections',
      orderBy: 'name COLLATE NOCASE ASC',
    );

    return maps
        .map((e) => ShelfSection.fromMap(e))
        .toList();
  }

  Future<ShelfSection?> getSectionById(
      String id) async {
    final db = await _databaseHelper.database;

    final maps = await db.query(
      'sections',
      where: 'id=?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) return null;

    return ShelfSection.fromMap(maps.first);
  }

  Future<int> updateSection(
      ShelfSection section) async {
    final db = await _databaseHelper.database;

    return db.update(
      'sections',
      section.toMap(),
      where: 'id=?',
      whereArgs: [section.id],
    );
  }

  Future<int> deleteSection(
      String id) async {
    final db = await _databaseHelper.database;

    return db.delete(
      'sections',
      where: 'id=?',
      whereArgs: [id],
    );
  }

  Future<bool> sectionExists(
      String name) async {
    final db = await _databaseHelper.database;

    final result = await db.query(
      'sections',
      where: 'LOWER(name)=?',
      whereArgs: [name.toLowerCase()],
      limit: 1,
    );

    return result.isNotEmpty;
  }

  Future<int> getSectionCount() async {
    final db = await _databaseHelper.database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM sections',
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> deleteAllSections() async {
    final db = await _databaseHelper.database;

    await db.delete('sections');
  }

  Future<int> getProductCount(
      String sectionName) async {
    final db = await _databaseHelper.database;

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*)
      FROM products
      WHERE sectionId=?
      ''',
      [sectionName],
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }
}