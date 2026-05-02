import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../controllers/money_controller.dart';
import '../models/transaction.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    final moneyController = Provider.of<MoneyController>(context);

    // Tính toán dữ liệu giả lập cho biểu đồ (Sau này bạn có thể map từ danh mục thực tế)
    double totalExpense = moneyController.filteredTransactions
      .where((tx) => tx.type == TransactionType.expense)
      .fold(0.0, (sum, item) => sum + item.amount);

  // --- DÁN 4 DÒNG CODE TÍNH TOÁN VÀO ĐÂY ---
  // Sử dụng filteredTransactions thay vì transactions để chỉ tính toán tháng hiện tại
  double food = moneyController.filteredTransactions
      .where((tx) => tx.type == TransactionType.expense && tx.category == 'Ăn uống')
      .fold(0.0, (sum, item) => sum + item.amount);

  double transport = moneyController.filteredTransactions
      .where((tx) => tx.type == TransactionType.expense && tx.category == 'Di chuyển')
      .fold(0.0, (sum, item) => sum + item.amount);

  double shopping = moneyController.filteredTransactions
      .where((tx) => tx.type == TransactionType.expense && tx.category == 'Mua sắm')
      .fold(0.0, (sum, item) => sum + item.amount);

  double others = moneyController.filteredTransactions
      .where((tx) => tx.type == TransactionType.expense && (tx.category == 'Khác' || tx.category == 'Lương'))
      .fold(0.0, (sum, item) => sum + item.amount);// 20%

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text("Phân tích chi tiêu", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Phần tổng quan chi tiêu
              _buildMonthPicker(context, moneyController), 
            
            const SizedBox(height: 20),
              
              _buildExpenseSummary(totalExpense, currencyFormat),
              const SizedBox(height: 30),

              // 2. Biểu đồ tròn trực quan
              const Text("Cơ cấu chi tiêu", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              _buildPieChart(food, transport, shopping, others, totalExpense),
              const SizedBox(height: 25),

              // 3. Chi tiết danh mục
              const Text("Chi tiết danh mục", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              _buildCategoryTile("Ăn uống & Cà phê", food, Colors.orange, food / totalExpense, currencyFormat),
              _buildCategoryTile("Di chuyển", transport, Colors.blue, transport / totalExpense, currencyFormat),
              _buildCategoryTile("Mua sắm giải trí", shopping, Colors.purple, shopping / totalExpense, currencyFormat),
              _buildCategoryTile("Khác & Lương", others, Colors.pinkAccent, others / totalExpense, currencyFormat),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMonthPicker(BuildContext context, MoneyController controller) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 10)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, size: 18, color: Color(0xFF2D62ED)),
            onPressed: () => controller.changeMonth(
              DateTime(controller.selectedDate.year, controller.selectedDate.month - 1),
            ),
          ),
          Text(
            "Tháng ${controller.selectedDate.month} / ${controller.selectedDate.year}",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: Color(0xFF2D62ED)),
            onPressed: () => controller.changeMonth(
              DateTime(controller.selectedDate.year, controller.selectedDate.month + 1),
            ),
          ),
        ],
      ),
    );
  }

  // Widget Tóm tắt chi phí
  Widget _buildExpenseSummary(double total, NumberFormat fmt) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Tổng chi tiêu tháng này", style: TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(height: 8),
          Text(
            fmt.format(total),
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.redAccent),
          ),
        ],
      ),
    );
  }

  // Widget Biểu đồ tròn (Pie Chart)
  Widget _buildPieChart(double food, double transport, double shopping, double others, double total) {
  if (total == 0) {
    return const SizedBox(
      height: 200,
      child: Center(
        child: Text(
          "Chưa có dữ liệu chi tiêu để vẽ biểu đồ",
          style: TextStyle(color: Colors.grey),
        ),
      ),
    );
  }

  // ====================================================================
  // 1. ĐẶT CODE TÍNH PHẦN TRĂM Ở ĐÂY (Ngay trên lệnh return Container)
  // ====================================================================
  double foodPercent = (food / total) * 100;
  double transportPercent = (transport / total) * 100;
  double shoppingPercent = (shopping / total) * 100;
  double othersPercent = (others / total) * 100;

  return Container(
    height: 220,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15)],
    ),
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row( // Thêm Row để chia đôi màn hình: Biểu đồ bên trái, Chú thích bên phải
        children: [
          // BÊN TRÁI: Biểu đồ tròn
          Expanded(
            flex: 5,
            child: PieChart(
              PieChartData(
                sectionsSpace: 4,
                centerSpaceRadius: 35, // Giảm một chút để vừa vặn với bố cục Row
                sections: [
                  PieChartSectionData(
                    color: Colors.orange,
                    value: food,
                    title: '${foodPercent.toStringAsFixed(0)}%',
                    radius: 45,
                    titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  PieChartSectionData(
                    color: Colors.blue,
                    value: transport,
                    title: '${transportPercent.toStringAsFixed(0)}%',
                    radius: 45,
                    titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  PieChartSectionData(
                    color: Colors.pink,
                    value: shopping,
                    title: '${shoppingPercent.toStringAsFixed(0)}%',
                    radius: 45,
                    titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  PieChartSectionData(
                    color: Colors.purple,
                    value: others,
                    title: '${othersPercent.toStringAsFixed(0)}%',
                    radius: 45,
                    titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 15),

          // ====================================================================
          // 2. BÊN PHẢI: ĐOẠN CODE HIỂN THỊ CHÚ THÍCH PHẦN TRĂM CỦA BẠN
          // ====================================================================
          Expanded(
            flex: 5,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildIndicator(Colors.orange, "Ăn uống", "${foodPercent.toStringAsFixed(1)}%"),
                _buildIndicator(Colors.blue, "Di chuyển", "${transportPercent.toStringAsFixed(1)}%"),
                _buildIndicator(Colors.pink, "Mua sắm", "${shoppingPercent.toStringAsFixed(1)}%"),
                _buildIndicator(Colors.purple, "Khác", "${othersPercent.toStringAsFixed(1)}%"),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _buildIndicator(Color color, String text, String percent) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        Text(percent, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    ),
  );
}

  // Widget Chi tiết từng danh mục
  Widget _buildCategoryTile(String name, double amount, Color color, double percent, NumberFormat fmt) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 4),
                Text("${(percent * 100).toStringAsFixed(1)}% của tổng chi tiêu", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              ],
            ),
          ),
          Text(
            "-${fmt.format(amount)}",
            style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ],
      ),
    );
  }
}