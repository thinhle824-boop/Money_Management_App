import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import 'package:fl_chart/fl_chart.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  bool _isSearching = false;
  bool _isExpenseView = true; // true: Chi tiêu, false: Thu nhập
  DateTime _focusedDate = DateTime.now();
  DateTime _viewingMonth = DateTime.now();
  final TextEditingController _searchController = TextEditingController();

  // --- Logic xử lý thời gian ---
  void _changeMonth(int offset) {
    setState(() {
      _focusedDate = DateTime(_focusedDate.year, _focusedDate.month + offset);
    });
  }

  void _showShareOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        height: 150,
        child: Column(
          children: [
            const Text('Chia sẻ báo cáo', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildShareIcon(Icons.link, 'Sao chép'),
                _buildShareIcon(Icons.picture_as_pdf, 'Xuất PDF'),
                _buildShareIcon(Icons.image, 'Ảnh'),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildShareIcon(IconData icon, String label) {
    return Column(
      children: [
        CircleAvatar(child: Icon(icon)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    
    // Lấy dữ liệu thực tế từ Provider
    final summaryData = provider.getCategorySummary(_isExpenseView, _focusedDate);
    final double totalInMonth = summaryData.fold(0, (sum, item) => sum + item['amount']);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildMonthSelector(),
          _buildReportSummary(provider, _viewingMonth),
          _buildSubNavigation(),
          Expanded(
            child: summaryData.isEmpty 
              ? _buildEmptyState()
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildChartSection(summaryData, totalInMonth),
                      const Divider(height: 1),
                      _buildAllocationList(summaryData),
                    ],
                  ),
                ),
          ),
        ],
      ),
    );
  }

  // --- 1. AppBar (Fix lỗi undefined) ---
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.teal[400],
      elevation: 0.5,
      leading: IconButton(
        icon: const Icon(Icons.share_outlined, color: Colors.white),
        onPressed: _showShareOptions,
      ),
      title: _isSearching
          ? TextField(
              controller: _searchController,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Tìm ngày: dd/mm/yyyy...',
                border: InputBorder.none,
              ),
            )
          : const Text('Báo cáo', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          centerTitle: true,
      actions: [
        IconButton(
          icon: Icon(_isSearching ? Icons.close : Icons.search, color: Colors.white),
          onPressed: () => setState(() => _isSearching = !_isSearching),
        ),
      ],
    );
  }

  Widget _buildMonthSelector() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _changeMonth(-1),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              DateFormat('MM / yyyy').format(_focusedDate),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () => _changeMonth(1),
          ),
        ],
      ),
    );
  }

  Widget _buildReportSummary(TransactionProvider provider, DateTime viewingMonth) {
  final fmt = NumberFormat('#,###');
  
  // Lọc giao dịch theo tháng/năm đang xem
  final monthlyTransactions = provider.transactions.where((tx) =>
      tx.date.month == viewingMonth.month && 
      tx.date.year == viewingMonth.year
  ).toList();

  // Tính toán số liệu
  double income = monthlyTransactions
      .where((tx) => !tx.isExpense)
      .fold(0, (sum, item) => sum + item.amount);
      
  double expense = monthlyTransactions
      .where((tx) => tx.isExpense)
      .fold(0, (sum, item) => sum + item.amount);

  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 4),
        )
      ],
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _summaryColumn('Thu nhập', fmt.format(income), Colors.green[600]!),
        _verticalDivider(),
        _summaryColumn('Chi tiêu', fmt.format(expense), Colors.red[600]!),
        _verticalDivider(),
        _summaryColumn('Thu chi', fmt.format(income - expense), Colors.blue[600]!),
      ],
    ),
  );
}

Widget _summaryColumn(String label, String amount, Color color) {
  return Expanded(
    child: Column(
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        const SizedBox(height: 4),
        FittedBox( // Giúp chữ tự co lại nếu số tiền quá lớn
          fit: BoxFit.scaleDown,
          child: Text(
            '$amount đ',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color),
          ),
        ),
      ],
    ),
  );
}

Widget _verticalDivider() {
  return Container(height: 30, width: 1, color: Colors.grey[200]);
}

  Widget _buildSubNavigation() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildSubNavItem('Chi tiêu', _isExpenseView, true),
          _buildSubNavItem('Thu nhập', !_isExpenseView, false),
        ],
      ),
    );
  }

  Widget _buildSubNavItem(String title, bool isActive, bool isExpenseTab) {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _isExpenseView = isExpenseTab),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? (isExpenseTab ? Colors.red[400] : Colors.green[400]) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isActive ? Colors.white : Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  // --- Các Widget hỗ trợ hiển thị dữ liệu ---

  Widget _buildChartSection(List<Map<String, dynamic>> data, double total) {
    final List<Color> chartColors = [
    Colors.blue, Colors.redAccent, Colors.orange, 
    Colors.purple, Colors.teal, Colors.amber, Colors.indigo
  ];

    return Container(
      height: 250,
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
          PieChartData(
            sectionsSpace: 2, // Khoảng cách giữa các miếng
            centerSpaceRadius: 70, // Độ rỗng ở giữa (tạo hình vòng nhẫn)
            startDegreeOffset: -90, // Bắt đầu vẽ từ đỉnh 12h
            sections: data.asMap().entries.map((entry) {
              int idx = entry.key;
              var item = entry.value;
              
              return PieChartSectionData(
                color: chartColors[idx % chartColors.length],
                value: item['amount'], // Giá trị thực tế
                title: '${(item['percent'] * 100).toStringAsFixed(0)}%', // Hiển thị % trên miếng
                radius: 20, // Độ dày của miếng bánh
                showTitle: item['percent'] > 0.05, // Chỉ hiện chữ nếu miếng đủ lớn (>5%)
                titleStyle: const TextStyle(
                  fontSize: 12, 
                  fontWeight: FontWeight.bold, 
                  color: Colors.white
                ),
              );
            }).toList(),
          ),
        ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _isExpenseView ? 'Tổng chi' : 'Tổng thu', 
                style: TextStyle(color: Colors.grey[600], fontSize: 13)
              ),
              const SizedBox(height: 4),
              Text(
                NumberFormat('#,###').format(total),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              Text('VNĐ', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildAllocationList(List<Map<String, dynamic>> data) {
    final List<Color> chartColors = [
    Colors.blue, Colors.redAccent, Colors.orange, 
    Colors.purple, Colors.teal, Colors.amber, Colors.indigo
  ];
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: data.length,
      separatorBuilder: (context, index) => const Divider(indent: 56, height: 1),
      itemBuilder: (context, index) {
        final item = data[index];
        final percent = (item['percent'] * 100).toStringAsFixed(1);
        
        return ListTile(
          leading: CircleAvatar(
            radius: 6,
            backgroundColor: chartColors[index % chartColors.length],
          ),
          title: Text(item['name']),
          subtitle: Text('$percent%'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${NumberFormat('#,###').format(item['amount'])} đ', 
                style: const TextStyle(fontWeight: FontWeight.bold)),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 50),
          Icon(Icons.bar_chart_rounded, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text('Không có dữ liệu trong tháng này', style: TextStyle(color: Colors.grey[500])),
        ],
      ),
    );
  }
}