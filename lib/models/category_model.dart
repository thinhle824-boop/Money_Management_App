import 'package:flutter/material.dart';

class CategoryModel {
  final int? id;          // Thêm ID để SQLite quản lý
  final String name;
  final IconData icon;
  final Color color;
  final bool isExpense;  // Thêm để phân biệt Thu hay Chi

  CategoryModel({
    this.id,
    required this.name,
    required this.icon,
    required this.color,
     this.isExpense = true // Bắt buộc truyền vào khi tạo mới
  });

  // --- PHƯƠNG THỨC MỚI ĐỂ FIX LỖI DATABASE ---

  // Chuyển Object thành Map để lưu vào SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'iconCode': icon.codePoint,
      'colorValue': color.value,
      'isExpense': isExpense ? 1 : 0,
    };
  }

  // Đọc dữ liệu từ SQLite chuyển lại thành Object
  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'],
      name: map['name'],
      icon: IconData(map['iconCode'], fontFamily: 'MaterialIcons'),
      color: Color(map['colorValue']),
      isExpense: map['isExpense'] == 1,
    );
  }
}

// --- CẬP NHẬT DANH SÁCH MOCK DATA CỦA BẠN ---
// Lưu ý: Mình đã thêm tham số isExpense vào từng cái

final List<CategoryModel> mockExpenseCategories = [
  CategoryModel(name: 'Ăn uống', icon: Icons.fastfood_rounded, color: Colors.orange, isExpense: true),
  CategoryModel(name: 'Di chuyển', icon: Icons.directions_car_rounded, color: Colors.blue, isExpense: true),
  CategoryModel(name: 'Y tế', icon: Icons.medical_services_rounded, color: Colors.redAccent, isExpense: true),
  CategoryModel(name: 'Mua sắm', icon: Icons.shopping_bag_rounded, color: Colors.purple, isExpense: true),
  CategoryModel(name: 'Giải trí', icon: Icons.sports_esports_rounded, color: Colors.teal, isExpense: true),
  CategoryModel(name: 'Hóa đơn', icon: Icons.receipt_rounded, color: Colors.green, isExpense: true),
  CategoryModel(name: 'Giáo dục', icon: Icons.school_rounded, color: Colors.indigo, isExpense: true),
  CategoryModel(name: 'Nhà cửa', icon: Icons.house_rounded, color: Colors.brown, isExpense: true),
  CategoryModel(name: 'Chỉnh sửa', icon: Icons.settings_rounded, color: Colors.grey, isExpense: true),
];

final List<CategoryModel> mockIncomeCategories = [
  CategoryModel(name: 'Tiền lương', icon: Icons.payments_rounded, color: Colors.green, isExpense: false),
  CategoryModel(name: 'Phụ cấp', icon: Icons.account_balance_wallet_rounded, color: Colors.blue, isExpense: false),
  CategoryModel(name: 'Tiền thưởng', icon: Icons.card_giftcard_rounded, color: Colors.orange, isExpense: false),
  CategoryModel(name: 'Đầu tư', icon: Icons.trending_up_rounded, color: Colors.purple, isExpense: false),
  CategoryModel(name: 'Thu nhập phụ', icon: Icons.work_outline_rounded, color: Colors.teal, isExpense: false),
  CategoryModel(name: 'Tiền lãi', icon: Icons.savings_rounded, color: Colors.indigo, isExpense: false),
  CategoryModel(name: 'Bán đồ', icon: Icons.storefront_rounded, color: Colors.brown, isExpense: false),
  CategoryModel(name: 'Khác', icon: Icons.more_horiz_rounded, color: Colors.blueGrey, isExpense: false),
  CategoryModel(name: 'Chỉnh sửa', icon: Icons.settings_rounded, color: Colors.grey, isExpense: false),
];