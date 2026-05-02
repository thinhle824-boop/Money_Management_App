import 'package:sqflite/sqflite.dart' as sql;
import 'package:path/path.dart';
import 'dart:async';
import '../models/transaction.dart';

class DBHelper {
  static sql.Database? _db;

  // Lấy kết nối database (nếu chưa có thì khởi tạo)
  static Future<sql.Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<sql.Database> _initDB() async {
    // Lấy đường dẫn lưu trữ cơ sở dữ liệu trên thiết bị
    String path = join(await sql.getDatabasesPath(), 'money_manager.db');
    
    return await sql.openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Tạo bảng lưu trữ giao dịch
        await db.execute('''
          CREATE TABLE transactions (
            id TEXT PRIMARY KEY,
            title TEXT,
            amount REAL,
            date TEXT,
            type TEXT,
            category TEXT
          )
        ''');
      },
    );
  }

  // Chèn một giao dịch mới vào Database
  static Future<void> insertTransaction(Transaction tx) async {
    final db = await database;
    await db.insert(
      'transactions',
      tx.toMap(),
      conflictAlgorithm: sql.ConflictAlgorithm.replace, // Nếu trùng ID sẽ ghi đè
    );
  }

  // Lấy toàn bộ danh sách giao dịch về
  static Future<List<Transaction>> getTransactions() async {
    final db = await database;
    // Sắp xếp theo ngày mới nhất lên đầu
    final List<Map<String, dynamic>> maps = await db.query('transactions', orderBy: 'date DESC');

    return List.generate(maps.length, (i) {
      return Transaction.fromMap(maps[i]);
    });
  }

  // Xóa một giao dịch (nếu sau này bạn cần tính năng vuốt để xóa)
  static Future<void> deleteTransaction(String id) async {
    final db = await database;
    await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}