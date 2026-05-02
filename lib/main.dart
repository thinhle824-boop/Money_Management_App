import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/money_controller.dart';
// Thay đổi import này để dẫn tới file chứa MainNavigation
import 'views/main_navigation.dart'; 

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => MoneyController(),
      child: const MoneyApp(),
    ),
  );
}

class MoneyApp extends StatelessWidget {
  const MoneyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Money Manager',
      theme: ThemeData(
        useMaterial3: true, 
        colorSchemeSeed: const Color(0xFF2D62ED),
        // Thêm font chữ Roboto hoặc font hệ thống để app trông hiện đại hơn
        fontFamily: 'Roboto', 
      ),
      // Thay đổi HomeScreen() thành MainNavigation()
      home: const MainNavigation(), 
    );
  }
}