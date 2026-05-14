import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/report_screen.dart';
import 'screens/budget_screen.dart';
import 'screens/other_screen.dart';
import 'package:provider/provider.dart';
import 'providers/transaction_provider.dart';
import 'providers/category_provider.dart'; // MỚI: Import CategoryProvider
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Khởi tạo định dạng ngày tháng tiếng Việt
  await initializeDateFormatting('vi', null);

  runApp(
    // Sử dụng MultiProvider để quản lý nhiều Provider cùng lúc
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => TransactionProvider()..fetchTransactions(),
        ),
        ChangeNotifierProvider(
          create: (context) => CategoryProvider()..fetchCategories(), // MỚI: Khởi tạo và tải danh mục
        ),
      ],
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
      theme: ThemeData(
        primarySwatch: Colors.teal, 
        useMaterial3: true,
        // Tùy chỉnh màu icon cho đồng bộ với theme teal của bạn
        navigationBarTheme: NavigationBarThemeData(
          iconTheme: WidgetStateProperty.all(const IconThemeData(color: Colors.white)),
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const MainNavigationShell(),
        '/calendar': (context) => const CalendarScreen(),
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
  final PageController _pageController = PageController();

  final List<Widget> _screens = [
    const HomeScreen(),
    const CalendarScreen(),
    const ReportScreen(),
    const BudgetScreen(),
    const OtherScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _pageController.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() => _selectedIndex = index);
        },
        physics: const NeverScrollableScrollPhysics(),
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        backgroundColor: Colors.teal[400],
        elevation: 10,
        // Màu vệt sáng khi nhấn vào icon
        indicatorColor: Colors.white.withOpacity(0.2), 
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.edit_rounded, color: Colors.white), 
            label: 'Nhập vào'
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_rounded, color: Colors.white), 
            label: 'Lịch'
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_rounded, color: Colors.white), 
            label: 'Báo cáo'
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_rounded, color: Colors.white), 
            label: 'Ngân sách'
          ),
          NavigationDestination(
            icon: Icon(Icons.more_horiz_rounded, color: Colors.white), 
            label: 'Khác'
          ),
        ],
      ),
    );
  }
}