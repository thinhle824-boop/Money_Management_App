import 'package:flutter/material.dart';

class CurrencyProvider with ChangeNotifier {
  String _currentCurrency = 'đ'; // Mặc định là Việt Nam Đồng
  String _currencyCode = 'VND';

  String get currentCurrency => _currentCurrency;
  String get currencyCode => _currencyCode;

  void changeCurrency(String symbol, String code) {
    _currentCurrency = symbol;
    _currencyCode = code;
    notifyListeners();
  }
}