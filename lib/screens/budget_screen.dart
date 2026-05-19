import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../providers/theme_provider.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Tải dữ liệu ngân sách từ SQLite khi vào màn hình
    Future.microtask(() => context.read<TransactionProvider>().loadBudgets());
  }

  void _changeMonth(int offset) {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + offset);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    
    // 1. Lấy chi tiêu thực tế từng hạng mục của tháng được chọn
    final summaryData = provider.getCategorySummary(true, _selectedDate, false);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(' Ngân sách', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: context.watch<ThemeProvider>().primaryColor,
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildMonthPickerRow(),
          // Truyền totalLimitFromDB vào thay vì biến giả 10tr
         
          
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Icon(Icons.list_alt, size: 18, color: Colors.grey),
                SizedBox(width: 8),
                Text('CHI TIẾT NGÂN SÁCH', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
          ),

          Expanded(
            child: summaryData.isEmpty 
              ? const Center(child: Text('Không có chi tiêu trong tháng này'))
              : ListView.builder(
                  itemCount: summaryData.length,
                  itemBuilder: (context, index) {
                    final item = summaryData[index];
                    final String name = item['name'];
                    final double spent = item['amount'];
                    
                    // Lấy hạn mức thật từ SQLite qua Provider
                    final double limit = provider.categoryBudgets[name] ?? 0;
                    final double percent = limit > 0 ? (spent / limit) : 0;

                    return _buildBudgetTile(name, spent, limit, percent, provider);
                  },
                ),
          ),
        ],
      ),
    );
  }

  // Card hiển thị tổng quan ngân sách tháng
  

  Widget _buildBudgetTile(String name, double spent, double limit, double percent, TransactionProvider provider) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              IconButton(
                icon: const Icon(Icons.edit_calendar, color: Colors.blue),
                onPressed: () => _showUpdateBudgetDialog(name, limit, provider),
              )
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: percent > 1 ? 1 : percent,
            backgroundColor: Colors.grey[100],
            color: percent > 0.9 ? Colors.red : Colors.blue,
            minHeight: 6,
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Đã dùng: ${NumberFormat('#,###').format(spent)}', style: const TextStyle(fontSize: 13)),
              Text('Hạn mức: ${NumberFormat('#,###').format(limit)}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
            ],
          )
        ],
      ),
    );
  }

  void _showUpdateBudgetDialog(String categoryName, double currentLimit, TransactionProvider provider) {
    final controller = TextEditingController(text: currentLimit > 0 ? currentLimit.toInt().toString() : "");
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Ngân sách $categoryName'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Nhập hạn mức tháng',
            suffixText: 'đ',
            hintText: 'Ví dụ: 2000000'
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              double newLimit = double.tryParse(controller.text) ?? 0;
              provider.updateBudget(categoryName, newLimit);
              Navigator.pop(context);
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthPickerRow() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(icon: const Icon(Icons.chevron_left), onPressed: () => _changeMonth(-1)),
          Text(
            DateFormat('MM / yyyy').format(_selectedDate),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          IconButton(icon: const Icon(Icons.chevron_right), onPressed: () => _changeMonth(1)),
        ],
      ),
    );
  }
}