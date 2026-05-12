import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../utils/database_helper.dart';

class TransactionProvider with ChangeNotifier {
  List<TransactionModel> _transactions = [];
  bool _isLoading = false;
  Map<String, double> _categoryBudgets = {}; // Di chuyển lên trên để dễ quản lý

  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;
  Map<String, double> get categoryBudgets => _categoryBudgets;

  // Lấy tổng thu nhập (Toàn bộ)
  double get totalIncome => _transactions
      .where((t) => !t.isExpense)
      .fold(0, (sum, item) => sum + item.amount);

  // Lấy tổng chi tiêu (Toàn bộ)
  double get totalExpense => _transactions
      .where((t) => t.isExpense)
      .fold(0, (sum, item) => sum + item.amount);

  // --- QUẢN LÝ GIAO DỊCH ---

  Future<void> fetchTransactions() async {
    _isLoading = true;
    notifyListeners();
    _transactions = await DatabaseHelper.instance.getAllTransactions();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    await DatabaseHelper.instance.insertTransaction(transaction);
    await fetchTransactions();
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    await DatabaseHelper.instance.updateTransaction(transaction);
    await fetchTransactions();
  }

  Future<void> deleteTransaction(int id) async {
    await DatabaseHelper.instance.deleteTransaction(id);
    await fetchTransactions();
  }

  // --- LOGIC BÁO CÁO (REPORT) ---

  List<Map<String, dynamic>> getCategorySummary(bool isExpense, DateTime date, bool isYearly) {
    final filtered = _transactions.where((tx) {
    bool matchType = tx.isExpense == isExpense;
    bool matchYear = tx.date.year == date.year;
    bool matchMonth = isYearly ? true : tx.date.month == date.month;
    return matchType && matchYear && matchMonth;
  }).toList();

    // 2. Tính tổng số tiền của riêng các mục đã lọc (tháng đó) để chia phần trăm cho chính xác
    double total = filtered.fold(0, (sum, item) => sum + item.amount);

    Map<String, double> summary = {};
    for (var tx in filtered) {
      summary[tx.categoryName] = (summary[tx.categoryName] ?? 0) + tx.amount;
    }

    return summary.entries.map((e) => {
      'name': e.key,
      'amount': e.value,
      'percent': total > 0 ? (e.value / total) : 0.0,
    }).toList();
  }

  // --- QUẢN LÝ NGÂN SÁCH (BUDGET) ---

  Future<void> loadBudgets() async {
    final List<Map<String, dynamic>> maps = await DatabaseHelper.instance.getBudgets();
    
    _categoryBudgets = {
      for (var item in maps) item['categoryName'] as String : item['amount'] as double
    };
    notifyListeners();
  }

  Future<void> updateBudget(String categoryName, double amount) async {
    await DatabaseHelper.instance.setBudget(categoryName, amount);
    _categoryBudgets[categoryName] = amount;
    notifyListeners();
  }
}