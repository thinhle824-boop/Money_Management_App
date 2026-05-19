import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../models/transaction_model.dart';
import 'EditTransactionScreen.dart';
import '../providers/theme_provider.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  
  // Ngày đang được chọn để xem chi tiết
  DateTime _selectedDate = DateTime.now();
  
  // Tháng/Năm đang hiển thị trên Grid lịch
  DateTime _viewingMonth = DateTime.now();

  // --- Logic xử lý thời gian ---
  
  void _onDayTap(DateTime day) {
    setState(() {
      _selectedDate = day;
    });
  }

  // --- UI Components ---

  @override
  Widget build(BuildContext context) {
    // Kết nối Provider
    final provider = context.watch<TransactionProvider>();
    
    // Lọc giao dịch cho ngày được chọn
    final dayTransactions = provider.transactions.where((tx) =>
      tx.date.day == _selectedDate.day &&
      tx.date.month == _selectedDate.month &&
      tx.date.year == _selectedDate.year
    ).toList();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Column(
          children: [
            _buildMonthSelector(),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  // Grid lịch hiển thị dữ liệu tháng
                  SliverToBoxAdapter(child: _buildCalendarGrid(provider.transactions)),
                  
                  // Dashboard tổng kết tháng
                  SliverToBoxAdapter(child: _buildSummaryDashboard(provider)),
                  
                  // Thanh tiêu đề hiển thị ngày đang chọn
                  SliverToBoxAdapter(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      color: Colors.grey[200],
                      child: Text(
                        DateFormat('dd/MM/yyyy (EEEE)', 'vi').format(_selectedDate), 
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)
                      ),
                    ),
                  ),
                  
                  // Danh sách giao dịch thực tế từ SQLite
                  _buildTransactionList(dayTransactions),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: context.watch<ThemeProvider>().primaryColor,
      elevation: 0,
      title: _isSearching 
        ? TextField(
            controller: _searchController,
            autofocus: true,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'Tìm kiếm...',
              hintStyle: TextStyle(color: Colors.white70),
              border: InputBorder.none,
            ),
          )
        : const Text('Lịch', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
      actions: [
        IconButton(
          icon: Icon(_isSearching ? Icons.close : Icons.search_rounded, color: Colors.white),
          onPressed: () => setState(() => _isSearching = !_isSearching),
        ),
      ],
    );
  }

  Widget _buildMonthSelector() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => setState(() => _viewingMonth = DateTime(_viewingMonth.year, _viewingMonth.month - 1)),
          ),
          const SizedBox(width: 20),
          Text(
            DateFormat('MM/yyyy').format(_viewingMonth),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 20),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () => setState(() => _viewingMonth = DateTime(_viewingMonth.year, _viewingMonth.month + 1)),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid(List<TransactionModel> allTransactions) {
    // Logic tính toán số ngày trong tháng
    final firstDayOfMonth = DateTime(_viewingMonth.year, _viewingMonth.month, 1);
    final lastDayOfMonth = DateTime(_viewingMonth.year, _viewingMonth.month + 1, 0);
    final daysInMonth = lastDayOfMonth.day;
    final leadingSpaces = firstDayOfMonth.weekday - 1; // Giả sử tuần bắt đầu từ T2

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(8),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 42, // 6 tuần
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 7,
          childAspectRatio: 0.8,
        ),
        itemBuilder: (context, index) {
          int dayNumber = index - leadingSpaces + 1;
          if (dayNumber <= 0 || dayNumber > daysInMonth) return const SizedBox();

          DateTime currentDay = DateTime(_viewingMonth.year, _viewingMonth.month, dayNumber);
          bool isSelected = _selectedDate.day == dayNumber && _selectedDate.month == _viewingMonth.month;

          // Tính tổng chi cho ngày này trên grid
          double dailyExpense = allTransactions
              .where((tx) => tx.isExpense && tx.date.day == dayNumber && tx.date.month == _viewingMonth.month && tx.date.year == _viewingMonth.year)
              .fold(0, (sum, item) => sum + item.amount);

          return GestureDetector(
            onTap: () => _onDayTap(currentDay),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.blue : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    dayNumber.toString(),
                    style: TextStyle(color: isSelected ? Colors.white : Colors.black87),
                  ),
                ),
                if (dailyExpense > 0)
                  Text(
                    '-${(dailyExpense / 1000).toStringAsFixed(0)}k',
                    style: const TextStyle(fontSize: 9, color: Colors.red),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTransactionList(List<TransactionModel> transactions) {
  if (transactions.isEmpty) {
    return const SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Text(
          'Không có giao dịch nào', 
          style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)
        )
      ),
    );
  }

  return SliverPadding(
    padding: const EdgeInsets.only(bottom: 20), // Tạo khoảng trống dưới cùng
    sliver: SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final item = transactions[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            elevation: 0.5, // Thêm một chút đổ bóng nhẹ
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: item.isExpense ? Colors.red[50] : Colors.green[50],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  item.isExpense ? Icons.remove : Icons.add, 
                  color: item.isExpense ? Colors.red : Colors.green,
                  size: 20,
                ),
              ),
              title: Text(
                item.categoryName, 
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)
              ),
              subtitle: Text(
                item.title.isEmpty ? 'Không có ghi chú' : item.title,
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
              // Phần trailing chứa cả Số tiền và Mũi tên điều hướng
              trailing: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8, // Khoảng cách giữa số tiền và mũi tên
                children: [
                  Text(
                    '${item.isExpense ? "-" : "+"}${NumberFormat('#,###').format(item.amount)} đ',
                    style: TextStyle(
                      color: item.isExpense ? Colors.red[700] : Colors.green[700],
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right, 
                    color: Colors.grey, 
                    size: 20
                  ),
                ],
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditTransactionScreen(transactionData: item)
                ),
              ),
            ),
          );
        },
        childCount: transactions.length,
      ),
    ),
  );
}

  Widget _buildSummaryDashboard(TransactionProvider provider) {
    final fmt = NumberFormat('#,###');
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _summaryItem('Thu', fmt.format(provider.totalIncome), Colors.green),
          _summaryItem('Chi', fmt.format(provider.totalExpense), Colors.red),
          _summaryItem('Tổng', fmt.format(provider.totalIncome - provider.totalExpense), Colors.blue),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, String amount, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(amount, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}