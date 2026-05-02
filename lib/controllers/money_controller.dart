import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../services/db_helper.dart';

class MoneyController with ChangeNotifier {
  List<Transaction> _transactions = [];

  List<Transaction> get transactions => _transactions;

  DateTime _selectedDate = DateTime.now();

  DateTime get selectedDate => _selectedDate;

  MoneyController() {
    loadTransactions(); // Tự động đọc dữ liệu SQLite khi app khởi động
  }

  double get totalBalance {
    return totalIncome - totalExpense;
  }

  double get totalIncome {
    return _transactions
        .where((tx) => tx.type == TransactionType.income)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get totalExpense {
    return _transactions
        .where((tx) => tx.type == TransactionType.expense)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  // Thêm giao dịch mới
  Future<void> addTransaction(String title, double amount, TransactionType type, String category) async {
    final newTx = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(), // Tạo ID duy nhất bằng timestamp
      title: title,
      amount: amount,
      date: DateTime.now(),
      type: type,
      category: category,
    );

    _transactions.insert(0, newTx);
    notifyListeners();

    // Lưu vào SQLite vĩnh viễn
    await DBHelper.insertTransaction(newTx);
  }

  // Đọc dữ liệu từ SQLite
  Future<void> loadTransactions() async {
    _transactions = await DBHelper.getTransactions();
    notifyListeners(); // Cập nhật giao diện sau khi lấy dữ liệu thành công
  }

  // Xóa giao dịch (Hữu ích khi bạn muốn mở rộng tính năng sau này)
  Future<void> removeTransaction(String id) async {
    _transactions.removeWhere((tx) => tx.id == id);
    notifyListeners();
    await DBHelper.deleteTransaction(id);
  }

  List<Transaction> get filteredTransactions {
  return _transactions.where((tx) {
    return tx.date.month == _selectedDate.month && tx.date.year == _selectedDate.year;
  }).toList();
}

void changeMonth(DateTime newDate) {
  _selectedDate = newDate;
  notifyListeners();
}
}