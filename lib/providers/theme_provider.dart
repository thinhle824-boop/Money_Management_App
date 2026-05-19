import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider with ChangeNotifier {
  // Màu mặc định là Teal giống như bạn đang dùng
  Color _primaryColor = Colors.teal[400]!;

  Color get primaryColor => _primaryColor;

  ThemeProvider() {
    _loadThemeFromPrefs();
  }

  Future<void> _loadThemeFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    // Đọc giá trị lưu dưới dạng số nguyên (int), key là 'theme_color'
    final int? colorValue = prefs.getInt('theme_color');
    
    if (colorValue != null) {
      _primaryColor = Color(colorValue); // Chuyển từ int ngược lại thành Color
      notifyListeners(); // Cập nhật giao diện toàn app
    }
  }

  Future<void> updateTheme(Color newColor) async {
    _primaryColor = newColor;
    notifyListeners(); // Đổi màu trên UI ngay lập tức

    // Lưu mã màu (dạng int) xuống bộ nhớ máy
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_color', newColor.value);
  }
}
