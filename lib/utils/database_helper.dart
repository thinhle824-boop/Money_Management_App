import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaction_model.dart';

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

    // Tăng version lên 2 nếu bạn đã từng chạy version 1 trước đó
    return await openDatabase(
      path, 
      version: 2, 
      onCreate: _createDB,
      onUpgrade: _onUpgrade, // Thêm hàm xử lý khi nâng cấp version
    );
  }

  Future _createDB(Database db, int version) async {
    // Tạo bảng giao dịch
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

    // MỚI: Tạo bảng ngân sách
    await db.execute('''
      CREATE TABLE budgets (
        categoryName TEXT PRIMARY KEY,
        amount REAL NOT NULL
      )
    ''');
  }

  // Hàm xử lý khi bạn nâng cấp app (ví dụ thêm bảng mà không muốn xóa app)
  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE budgets (
          categoryName TEXT PRIMARY KEY,
          amount REAL NOT NULL
        )
      ''');
    }
  }

  // --- CÁC HÀM TƯƠNG TÁC DỮ LIỆU (TRANSACTIONS) ---
  
  Future<int> insertTransaction(TransactionModel transaction) async {
    final db = await instance.database;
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

  // --- MỚI: CÁC HÀM TƯƠNG TÁC DỮ LIỆU (BUDGETS) ---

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