import 'package:flutter/material.dart';

class CategoryModel {
  final String name;
  final IconData icon;
  final Color color;
  CategoryModel({required this.name, required this.icon, required this.color});
}

final List<CategoryModel> mockExpenseCategories = [
  CategoryModel(name: 'Ăn uống', icon: Icons.fastfood_rounded, color: Colors.orange),
  CategoryModel(name: 'Di chuyển', icon: Icons.directions_car_rounded, color: Colors.blue),
  CategoryModel(name: 'Y tế', icon: Icons.medical_services_rounded, color: Colors.redAccent),
  CategoryModel(name: 'Mua sắm', icon: Icons.shopping_bag_rounded, color: Colors.purple),
  CategoryModel(name: 'Giải trí', icon: Icons.sports_esports_rounded, color: Colors.teal),
  CategoryModel(name: 'Hóa đơn', icon: Icons.receipt_rounded, color: Colors.green),
  CategoryModel(name: 'Giáo dục', icon: Icons.school_rounded, color: Colors.indigo),
  CategoryModel(name: 'Nhà cửa', icon: Icons.house_rounded, color: Colors.brown),
  CategoryModel(name: 'Chỉnh sửa', icon: Icons.settings_rounded, color: Colors.grey),
];

final List<CategoryModel> mockIncomeCategories = [
  CategoryModel(name: 'Tiền lương', icon: Icons.payments_rounded, color: Colors.green),
  CategoryModel(name: 'Phụ cấp', icon: Icons.account_balance_wallet_rounded, color: Colors.blue),
  CategoryModel(name: 'Tiền thưởng', icon: Icons.card_giftcard_rounded, color: Colors.orange),
  CategoryModel(name: 'Đầu tư', icon: Icons.trending_up_rounded, color: Colors.purple),
  CategoryModel(name: 'Thu nhập phụ', icon: Icons.work_outline_rounded, color: Colors.teal),
  CategoryModel(name: 'Tiền lãi', icon: Icons.savings_rounded, color: Colors.indigo),
  CategoryModel(name: 'Bán đồ', icon: Icons.storefront_rounded, color: Colors.brown),
  CategoryModel(name: 'Khác', icon: Icons.more_horiz_rounded, color: Colors.blueGrey),
  CategoryModel(name: 'Chỉnh sửa', icon: Icons.settings_rounded, color: Colors.grey),
];