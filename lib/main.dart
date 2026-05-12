import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/report_screen.dart';
import 'screens/budget_screen.dart';
import 'screens/other_screen.dart';
import 'package:provider/provider.dart';
import 'providers/transaction_provider.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('vi', null);

  runApp(
    ChangeNotifierProvider(
      create: (context) => TransactionProvider()..fetchTransactions(), // Khởi tạo và tải DB ngay khi mở app
      child: const MoneyManagerApp(),
    ),
  );
}

class MoneyManagerApp extends StatelessWidget {
  const MoneyManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
  return MaterialApp(
    title: 'Quản lý tài chính',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(primarySwatch: Colors.teal, useMaterial3: true),
    
    // 1. XÓA dòng home: const MainNavigationShell(),
    // 2. Dùng initialRoute để chỉ định điểm bắt đầu
    initialRoute: '/', 
    
    routes: {
      '/': (context) => const MainNavigationShell(), // Màn hình có Bottom Bar là gốc
      '/calendar': (context) => const CalendarScreen(), // Màn hình Lịch riêng biệt
      '/report': (context) => const ReportScreen(),
    },
  );
}
}

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _selectedIndex = 0;
  
  // PageController giúp điều khiển việc trượt/chuyển trang
  final PageController _pageController = PageController();

  // Danh sách các màn hình tương ứng với các Tab
  final List<Widget> _screens = [
    const HomeScreen(),      // Index 0: Nhập vào
    const CalendarScreen(),  // Index 1: Lịch
    const ReportScreen(),   // Index 2: Báo cáo
    const BudgetScreen(), // Index 3: Ngân sách
    const OtherScreen(), // Index 4: Khác
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    // Chuyển trang mượt mà
    _pageController.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // PageView chứa các màn hình, cho phép chuyển đổi qua lại
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() => _selectedIndex = index);
        },
        physics: const NeverScrollableScrollPhysics(), // Tắt vuốt tay để bắt buộc dùng menu
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        backgroundColor: Colors.teal[400],
        elevation: 10,
        indicatorColor: Colors.white70.withOpacity(0.1),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.edit_rounded), label: 'Nhập vào'),
          NavigationDestination(icon: Icon(Icons.calendar_month_rounded), label: 'Lịch'),
          NavigationDestination(icon: Icon(Icons.pie_chart_rounded), label: 'Báo cáo'),
          NavigationDestination(icon: Icon(Icons.account_balance_rounded), label: 'Ngân sách'),
          NavigationDestination(icon: Icon(Icons.more_horiz_rounded), label: 'Khác'),
        ],
      ),
    );
  }
}