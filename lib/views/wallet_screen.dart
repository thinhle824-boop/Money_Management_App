import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../controllers/money_controller.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    final moneyController = Provider.of<MoneyController>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text("Ví của tôi", style: TextStyle(fontWeight: FontWeight.bold)),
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
              // 1. Tổng tài sản hiện có
              _buildTotalAssets(moneyController.totalBalance, currencyFormat),
              const SizedBox(height: 25),

              // 2. Danh sách các nguồn tiền (Nguồn thanh toán)
              const Text("Nguồn tiền", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _buildWalletSourceTile("Tiền mặt", "Ví cá nhân", moneyController.totalBalance * 0.3, Icons.payments, Colors.green, currencyFormat),
              _buildWalletSourceTile("Ngân hàng Techcombank", "0123456789", moneyController.totalBalance * 0.6, Icons.account_balance, Colors.redAccent, currencyFormat),
              _buildWalletSourceTile("Ví Momo", "Liên kết", moneyController.totalBalance * 0.1, Icons.wallet, Colors.pink, currencyFormat),
              
              const SizedBox(height: 25),

              // 3. Hạn mức chi tiêu & Cảnh báo
              const Text("Hạn mức & Tiết kiệm", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _buildSavingGoalCard("Quỹ dự phòng khẩn cấp", 50000000, 15000000, Colors.teal, currencyFormat),
            ],
          ),
        ),
      ),
    );
  }

  // Widget hiển thị Tổng tài sản
  Widget _buildTotalAssets(double balance, NumberFormat fmt) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF334155)], // Tone tối sang trọng
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: const Color(0xFF0F172A).withOpacity(0.2), blurRadius: 15, offset: const Offset(0, 8))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Tổng tài sản khả dụng", style: TextStyle(color: Colors.white60, fontSize: 14)),
          const SizedBox(height: 8),
          Text(
            fmt.format(balance),
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 15),
          const Divider(color: Colors.white24),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text("Số lượng ví: 3", style: TextStyle(color: Colors.white70, fontSize: 12)),
              Text("Trạng thái: Tốt", style: TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          )
        ],
      ),
    );
  }

  // Widget hiển thị chi tiết từng nguồn tiền
  Widget _buildWalletSourceTile(String title, String subtitle, double amount, IconData icon, Color color, NumberFormat fmt) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 4),
                Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              ],
            ),
          ),
          Text(
            fmt.format(amount),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  // Widget hiển thị Mục tiêu tiết kiệm (Savings Goal)
  Widget _buildSavingGoalCard(String title, double target, double current, Color color, NumberFormat fmt) {
    double progress = current / target;
    if (progress > 1.0) progress = 1.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              Text("${(progress * 100).toStringAsFixed(0)}%", style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Đã tích lũy: ${fmt.format(current)}", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              Text("Mục tiêu: ${fmt.format(target)}", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}