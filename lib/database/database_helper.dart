import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' show databaseFactory;
import 'package:path/path.dart';
import '../constants/app_constants.dart';
import '../models/product.dart';
import '../models/stock_history.dart';

/// Database helper for SQLite operations
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  static bool _isInitializing = false;

  DatabaseHelper._init();

  /// Get database instance (thread-safe lazy initialization)
  Future<Database> get database async {
    // Return existing database if available and open
    if (_database != null && _database!.isOpen) {
      return _database!;
    }

    // Wait if initialization is already in progress
    while (_isInitializing) {
      await Future.delayed(const Duration(milliseconds: 50));
      if (_database != null && _database!.isOpen) {
        return _database!;
      }
    }

    // Start initialization
    _isInitializing = true;
    try {
      _database = await _initDB();
      return _database!;
    } finally {
      _isInitializing = false;
    }
  }

  /// Initialize the database
  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), AppConstants.databaseName);
    return await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: AppConstants.databaseVersion,
        onCreate: _createDB,
      ),
    );
  }

  /// Create database tables
  Future<void> _createDB(Database db, int version) async {
    // Products table
    await db.execute('''
      CREATE TABLE products (
        productId TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        currentStock INTEGER NOT NULL,
        imagePath TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        addedBy TEXT NOT NULL
      )
    ''');

    // Stock history table
    await db.execute('''
      CREATE TABLE stock_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        productId TEXT NOT NULL,
        previousStock INTEGER NOT NULL,
        newStock INTEGER NOT NULL,
        changeAmount INTEGER NOT NULL,
        timestamp TEXT NOT NULL,
        FOREIGN KEY (productId) REFERENCES products (productId)
      )
    ''');
  }

  // ==================== PRODUCT OPERATIONS ====================

  /// Insert a new product
  Future<int> insertProduct(Product product) async {
    final db = await database;
    return await db.insert(
      'products',
      product.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  /// Get all products
  Future<List<Product>> getAllProducts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      orderBy: 'createdAt DESC',
    );
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

  /// Get product by ID
  Future<Product?> getProductById(String productId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'productId = ?',
      whereArgs: [productId],
    );
    if (maps.isEmpty) return null;
    return Product.fromMap(maps.first);
  }

  /// Search products by ID (partial match)
  Future<List<Product>> searchProductsByIdFilter(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'productId LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'createdAt DESC',
    );
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

  /// Update a product
  Future<int> updateProduct(Product product) async {
    final db = await database;
    return await db.update(
      'products',
      product.toMap(),
      where: 'productId = ?',
      whereArgs: [product.productId],
    );
  }

  /// Delete a product
  Future<int> deleteProduct(String productId) async {
    final db = await database;
    // First delete stock history
    await db.delete(
      'stock_history',
      where: 'productId = ?',
      whereArgs: [productId],
    );
    // Then delete product
    return await db.delete(
      'products',
      where: 'productId = ?',
      whereArgs: [productId],
    );
  }

  /// Check if product ID exists
  Future<bool> productIdExists(String productId) async {
    final product = await getProductById(productId);
    return product != null;
  }

  // ==================== STOCK HISTORY OPERATIONS ====================

  /// Add stock history entry
  Future<int> addStockHistory(StockHistory history) async {
    final db = await database;
    return await db.insert('stock_history', history.toMap());
  }

  /// Get stock history for a product
  Future<List<StockHistory>> getStockHistory(String productId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'stock_history',
      where: 'productId = ?',
      whereArgs: [productId],
      orderBy: 'timestamp DESC',
    );
    return List.generate(maps.length, (i) => StockHistory.fromMap(maps[i]));
  }

  /// Close database
  Future<void> close() async {
    final db = await database;
    db.close();
  }
}
