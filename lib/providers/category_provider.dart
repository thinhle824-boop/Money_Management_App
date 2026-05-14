import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../utils/database_helper.dart';

class CategoryProvider with ChangeNotifier {
  List<CategoryModel> _expenseCategories = [];
  List<CategoryModel> _incomeCategories = [];
  bool _isLoading = false;

  List<CategoryModel> get expenseCategories => _expenseCategories;
  List<CategoryModel> get incomeCategories => _incomeCategories;
  bool get isLoading => _isLoading;

  // Hàm load dữ liệu chính
  Future<void> fetchCategories() async {
    _isLoading = true;
    notifyListeners();

    final data = await DatabaseHelper.instance.getAllCategories();
    
    if (data.isNotEmpty) {
      // Nếu có dữ liệu trong DB, phân loại vào 2 list
      _expenseCategories = data.where((c) => c.isExpense).toList();
      _incomeCategories = data.where((c) => !c.isExpense).toList();
      
      _addEditButtons(); // Thêm nút chỉnh sửa ảo
    } else {
      // Nếu DB trống (lần đầu cài app), lấy từ mock data và lưu vào DB
      await _seedInitialData();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Hàm chèn dữ liệu mẫu vào DB lần đầu tiên
  Future<void> _seedInitialData() async {
    // Lấy dữ liệu từ file model (bỏ các nút Chỉnh sửa vì nút đó là ảo, không lưu DB)
    final List<CategoryModel> initialExpenses = mockExpenseCategories
        .where((c) => c.name != 'Chỉnh sửa').toList();
    final List<CategoryModel> initialIncomes = mockIncomeCategories
        .where((c) => c.name != 'Chỉnh sửa').toList();

    // Lưu từng mục vào Database
    for (var cat in initialExpenses) {
      await DatabaseHelper.instance.insertCategory(cat);
    }
    for (var cat in initialIncomes) {
      await DatabaseHelper.instance.insertCategory(cat);
    }

    // Sau khi lưu xong, load lại từ DB để hiển thị
    final data = await DatabaseHelper.instance.getAllCategories();
    _expenseCategories = data.where((c) => c.isExpense).toList();
    _incomeCategories = data.where((c) => !c.isExpense).toList();
    
    _addEditButtons();
  }

  // Hàm thêm nút Chỉnh sửa vào cuối danh sách hiển thị
  void _addEditButtons() {
    _expenseCategories.add(CategoryModel(
      name: 'Chỉnh sửa',
      icon: Icons.settings_rounded,
      color: Colors.grey,
      isExpense: true,
    ));

    _incomeCategories.add(CategoryModel(
      name: 'Chỉnh sửa',
      icon: Icons.settings_rounded,
      color: Colors.grey,
      isExpense: false,
    ));
  }

  Future<void> addCategory(CategoryModel category) async {
    // 1. Lưu vào SQLite
    await DatabaseHelper.instance.insertCategory(category);
    
    // 2. Load lại toàn bộ từ DB để đồng bộ
    // Không set _isLoading = true ở đây để tránh hiện xoay xoay gây khó chịu
    final data = await DatabaseHelper.instance.getAllCategories();
    _expenseCategories = data.where((c) => c.isExpense).toList();
    _incomeCategories = data.where((c) => !c.isExpense).toList();
    
    _addEditButtons();
    notifyListeners();
  }
}