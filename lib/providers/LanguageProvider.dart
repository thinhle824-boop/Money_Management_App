import 'package:flutter/material.dart';

class LanguageProvider with ChangeNotifier {
  // Ngôn ngữ mặc định
  Locale _currentLocale = const Locale('vi', 'VN');

  Locale get currentLocale => _currentLocale;

  // Bản dịch mẫu (Sau này bạn nên dùng file JSON)
  static final Map<String, Map<String, String>> _localizedValues = {
    'vi': {
      'settings': 'Cài đặt',
      'language': 'Ngôn ngữ',
      'home': 'Trang chủ',
      // ... thêm các từ khóa khác
    },
    'en': {
      'settings': 'Settings',
      'language': 'Language',
      'home': 'Home',
    },
    // ... thêm các ngôn ngữ khác
  };

  void changeLanguage(String languageCode, String countryCode) {
    _currentLocale = Locale(languageCode, countryCode);
    notifyListeners(); // Cập nhật lại toàn bộ UI
  }

  String translate(String key) {
    return _localizedValues[_currentLocale.languageCode]?[key] ?? key;
  }
}