import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/product.dart';

class ProductRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<int> insertProduct(Product product) async {
    final Database db = await _databaseHelper.database;

    final existing = await getProductByBarcode(product.barcode);

    if (existing != null) {
      throw Exception('Barcode already exists');
    }

    final now = DateTime.now();

    final newProduct = product.copyWith(
      createdAt: now,
      updatedAt: now,
      coverImage: product.images.isNotEmpty
          ? product.images.first
          : product.coverImage,
    );

    return await db.insert(
      'products',
      newProduct.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<Product>> getAllProducts() async {
    final Database db = await _databaseHelper.database;

    final maps = await db.query(
      'products',
      orderBy: 'createdAt DESC',
    );

    return maps.map(Product.fromMap).toList();
  }

  Future<Product?> getProductById(String id) async {
    final Database db = await _databaseHelper.database;

    final result = await db.query(
      'products',
      where: 'id=?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return Product.fromMap(result.first);
  }

  Future<Product?> getProductByBarcode(String barcode) async {
    final Database db = await _databaseHelper.database;

    final result = await db.query(
      'products',
      where: 'barcode=?',
      whereArgs: [barcode],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return Product.fromMap(result.first);
  }

  Future<List<Product>> searchProducts(String keyword) async {
    final Database db = await _databaseHelper.database;

    final result = await db.query(
      'products',
      where: 'barcode LIKE ? OR name LIKE ?',
      whereArgs: [
        '%$keyword%',
        '%$keyword%',
      ],
      orderBy: 'createdAt DESC',
    );

    return result.map(Product.fromMap).toList();
  }

  Future<int> updateProduct(Product product) async {
    final Database db = await _databaseHelper.database;

    final existing = await getProductByBarcode(product.barcode);

    if (existing != null && existing.id != product.id) {
      throw Exception('Barcode already exists');
    }

    final updatedProduct = product.copyWith(
      updatedAt: DateTime.now(),
      coverImage: product.images.isNotEmpty
          ? product.images.first
          : product.coverImage,
    );

    return await db.update(
      'products',
      updatedProduct.toMap(),
      where: 'id=?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(String id) async {
    final Database db = await _databaseHelper.database;

    return await db.delete(
      'products',
      where: 'id=?',
      whereArgs: [id],
    );
  }

  Future<int> getProductCount() async {
    final Database db = await _databaseHelper.database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM products',
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> deleteAllProducts() async {
    final Database db = await _databaseHelper.database;

    await db.delete('products');
  }
}