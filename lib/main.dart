import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/report_screen.dart';
import 'screens/budget_screen.dart';
import 'screens/other_screen.dart';
import 'package:provider/provider.dart';
import 'providers/transaction_provider.dart';
import 'providers/category_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/LanguageProvider.dart';
import 'providers/CurrencyProvider.dart';
import 'package:easy_localization/easy_localization.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  runApp(
    // Bọc EasyLocalization ở ngoài cùng
    EasyLocalization(
      supportedLocales: const [Locale('vi', 'VN'), Locale('en', 'US')],
      path: 'assets/langs',
      fallbackLocale: const Locale('vi', 'VN'),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => LanguageProvider()),
          ChangeNotifierProvider(create: (_) => CurrencyProvider()),
          ChangeNotifierProvider(create: (context) => TransactionProvider()..fetchTransactions()),
          ChangeNotifierProvider(create: (context) => CategoryProvider()..fetchCategories()),
        ],
        child: const MoneyManagerApp(),
      ),
    ),
  );
}

class MoneyManagerApp extends StatelessWidget {
  const MoneyManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return MaterialApp(
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      title: 'Quản lý tài chính',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
       primaryColor: themeProvider.primaryColor,
        appBarTheme: AppBarTheme(backgroundColor: themeProvider.primaryColor),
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
        backgroundColor: context.watch<ThemeProvider>().primaryColor,
        elevation: 10,
        // Màu vệt sáng khi nhấn vào icon
        indicatorColor: Colors.white.withOpacity(0.2), 
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.edit_rounded, color: Colors.white), 
            label: 'input_tab'.tr()
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_rounded, color: Colors.white), 
            label: 'calendar_tab'.tr()
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_rounded, color: Colors.white), 
            label: 'report_tab'.tr()
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_rounded, color: Colors.white), 
            label: 'budget_tab'.tr()
          ),
          NavigationDestination(
            icon: Icon(Icons.more_horiz_rounded, color: Colors.white), 
            label: 'other_tab'.tr()
          ),
        ],
      ),
    );
  }
}