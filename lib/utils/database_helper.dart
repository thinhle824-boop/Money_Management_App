import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart'; 
import 'package:flutter/material.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('transactions.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path, 
      version: 3, // Nâng lên bản 3 để cập nhật bảng categories
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _createDB(Database db, int version) async {
    // 1. Tạo bảng giao dịch
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        categoryName TEXT NOT NULL,
        isExpense INTEGER NOT NULL
      )
    ''');

    // 2. Tạo bảng ngân sách
    await db.execute('''
      CREATE TABLE budgets (
        categoryName TEXT PRIMARY KEY,
        amount REAL NOT NULL
      )
    ''');

    // 3. Tạo bảng danh mục
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        iconCode INTEGER NOT NULL,
        colorValue INTEGER NOT NULL,
        isExpense INTEGER NOT NULL
      )
    ''');

    // Tự động chèn dữ liệu mẫu
    await _seedCategories(db);
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('CREATE TABLE budgets (categoryName TEXT PRIMARY KEY, amount REAL NOT NULL)');
    }
    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE categories (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          iconCode INTEGER NOT NULL,
          colorValue INTEGER NOT NULL,
          isExpense INTEGER NOT NULL
        )
      ''');
      await _seedCategories(db);
    }
  }

  // Hàm chèn dữ liệu mặc định (Dành cho lần đầu cài app)
  Future<void> _seedCategories(Database db) async {
    final List<Map<String, dynamic>> initialCategories = [
      {'name': 'Ăn uống', 'iconCode': Icons.fastfood_rounded.codePoint, 'colorValue': Colors.orange.value, 'isExpense': 1},
      {'name': 'Di chuyển', 'iconCode': Icons.directions_car_rounded.codePoint, 'colorValue': Colors.blue.value, 'isExpense': 1},
      {'name': 'Tiền lương', 'iconCode': Icons.payments_rounded.codePoint, 'colorValue': Colors.green.value, 'isExpense': 0},
      {'name': 'Giải trí', 'iconCode': Icons.movie_rounded.codePoint, 'colorValue': Colors.purple.value, 'isExpense': 1},
      {'name': 'Mua sắm', 'iconCode': Icons.shopping_cart_rounded.codePoint, 'colorValue': Colors.red.value, 'isExpense': 1},
      {'name': 'Đầu tư', 'iconCode': Icons.trending_up_rounded.codePoint, 'colorValue': Colors.teal.value, 'isExpense': 0},
      {'name': 'Sức khỏe', 'iconCode': Icons.health_and_safety_rounded.codePoint, 'colorValue': Colors.pink.value, 'isExpense': 1},
      {'name': 'Mỹ phẩm', 'iconCode': Icons.brush_rounded.codePoint, 'colorValue': Colors.brown.value, 'isExpense': 1},
      {'name': 'Liên lạc', 'iconCode': Icons.phone_rounded.codePoint, 'colorValue': Colors.cyan.value, 'isExpense': 1},
      {'name': 'Tiền thưởng', 'iconCode': Icons.card_giftcard_rounded.codePoint, 'colorValue': Colors.lime.value, 'isExpense': 0},
      {'name': 'Học phí', 'iconCode': Icons.school_rounded.codePoint, 'colorValue': Colors.indigo.value, 'isExpense': 1},
      {'name': 'Thu phụ cấp', 'iconCode': Icons.attach_money_rounded.codePoint, 'colorValue': Colors.amber.value, 'isExpense': 0},
      // Bạn có thể thêm các mục khác vào đây
    ];

    for (var cat in initialCategories) {
      await db.insert('categories', cat);
    }
  }

  // --- CÁC HÀM CHO CATEGORIES (MỚI) ---

  Future<int> insertCategory(CategoryModel category) async {
    final db = await instance.database;
    return await db.insert('categories', category.toMap());
  }

  Future<List<CategoryModel>> getAllCategories() async {
    final db = await instance.database;
    final result = await db.query('categories');
    return result.map((json) => CategoryModel.fromMap(json)).toList();
  }

  // --- CÁC HÀM CHO TRANSACTIONS ---
  
  Future<int> insertTransaction(TransactionModel transaction) async {
    final db = await instance.database;
    // SỬA LỖI: Phải chèn vào bảng transactions và dùng đúng model transaction
    return await db.insert('transactions', transaction.toMap());
  }

  Future<List<TransactionModel>> getAllTransactions() async {
    final db = await instance.database;
    final result = await db.query('transactions', orderBy: 'date DESC');
    return result.map((json) => TransactionModel.fromMap(json)).toList();
  }

  Future<int> updateTransaction(TransactionModel transaction) async {
    final db = await instance.database;
    return db.update('transactions', transaction.toMap(), where: 'id = ?', whereArgs: [transaction.id]);
  }

  Future<int> deleteTransaction(int id) async {
    final db = await instance.database;
    return await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  // --- CÁC HÀM CHO BUDGETS ---

  Future<int> setBudget(String category, double amount) async {
    final db = await instance.database;
    return await db.insert(
      'budgets', 
      {'categoryName': category, 'amount': amount},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getBudgets() async {
    final db = await instance.database;
    return await db.query('budgets');
  }
}