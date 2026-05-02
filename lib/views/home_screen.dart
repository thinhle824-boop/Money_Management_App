import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../controllers/money_controller.dart';
import '../models/transaction.dart';
import 'quick_actions/send_money_screen.dart';
import 'quick_actions/topup_screen.dart';
import 'quick_actions/bill_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
 Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    final moneyController = Provider.of<MoneyController>(context);

    return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              _buildBalanceCard(moneyController, currencyFormat),
              _buildQuickActions(context),
              _buildMonthPicker(context, moneyController),
              
              // 2. Tích hợp _buildBudgetProgress (Tiến độ ngân sách)
              _buildSectionHeader("Ngân sách tháng này", () {}),
              _buildBudgetProgress(moneyController),
              
              _buildSectionHeader("Giao dịch gần đây", () {}),
              _buildRecentTransactions(moneyController, currencyFormat),
              
              // Padding dưới cùng để không bị che bởi BottomNav
              const SizedBox(height: 100),
            ],
          ),
         );
  }

  void _handleQuickAction(BuildContext context, String actionName) {
  Widget nextScreen;

  switch (actionName) {
    case "Gửi tiền":
      nextScreen = const SendMoneyScreen();
      break;
    case "Nạp tiền":
      nextScreen = const TopupScreen();
      break;
    case "Hóa đơn":
      nextScreen = const BillScreen();
      break;
    default:
      // Hiển thị thông báo nếu là nút "Thêm" hoặc chưa có màn hình
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tính năng $actionName đang được phát triển!'))
      );
      return;
  }

  // Lệnh chuyển trang
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => nextScreen),
  );
}

  // 1. Header Chào hỏi
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Xin chào bạn,", style: TextStyle(color: const Color.fromARGB(255, 67, 173, 127), fontSize: 14)),
              const Text("DuMi", style: TextStyle(color:Color.fromARGB(255, 8, 169, 99), fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
          const CircleAvatar(
            radius: 22,
            backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=a'),
          )
        ],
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

  // 2. Thẻ số dư Gradient cực đẹp
  Widget _buildBalanceCard(MoneyController controller, NumberFormat fmt) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        // !!! CHÚ Ý CÁC DÒNG DƯỚI ĐÂY !!!
        // CHỈ sử dụng 'gradient', KHÔNG sử dụng 'color' ở đây
        gradient: const LinearGradient(
          colors: [
            Color.fromARGB(255, 99, 223, 183), // Màu xanh đậm
            Color.fromARGB(255, 10, 149, 43), // Màu xanh nhạt hơn
          ],
          begin: Alignment.topLeft,    // Điểm bắt đầu (góc trên trái)
          end: Alignment.bottomRight, // Điểm kết thúc (góc dưới phải)
        ),
        // Bo góc cho thẻ
        borderRadius: BorderRadius.circular(28),
        // Thêm bóng đổ để thẻ "nổi" lên
        boxShadow: [
          BoxShadow(
            color: const Color.fromARGB(255, 106, 233, 146).withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      // --- Phần nội dung bên trong thẻ (Giữ nguyên hoặc cập nhật như dưới) ---
      child: Stack(
        children: [
          // Hiệu ứng vòng tròn mờ trang trí
          Positioned(
            right: -20,
            top: -20,
            child: CircleAvatar(
              radius: 60,
              backgroundColor: Colors.white.withOpacity(0.1),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Tổng số dư",
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  fmt.format(controller.totalBalance), // DATA THỰC
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                // Hiển thị tóm tắt Thu/Chi
                Row(
                  children: [
                    _cardInfoItem(Icons.arrow_downward, "Thu",
                        fmt.format(controller.totalIncome)),
                    const SizedBox(width: 30),
                    _cardInfoItem(Icons.arrow_upward, "Chi",
                        fmt.format(controller.totalExpense)),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardInfoItem(IconData icon, String label, String amount) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white24,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.white, size: 16),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
            Text(amount,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        )
      ],
    );
  }

  // 3. Nút chức năng nhanh
  Widget _buildQuickActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _actionBtn(
            context,
            Icons.send_rounded,
            "Gửi tiền",
            Colors.orange,
            () => _handleQuickAction(context, "Gửi tiền"),
          ),
          _actionBtn(
            context,
            Icons.account_balance_wallet,
            "Nạp tiền",
            Colors.green,
            () => _handleQuickAction(context, "Nạp tiền"),
          ),
          _actionBtn(
            context,
            Icons.receipt_long,
            "Hóa đơn",
            Colors.purple,
            () => _handleQuickAction(context, "Hóa đơn"),
          ),
          _actionBtn(
            context,
            Icons.grid_view_rounded,
            "Thêm",
            Colors.blue,
            () => _handleQuickAction(context, "Tùy chọn khác"),
          ),
        ],
      ),
    );
  }

  Widget _actionBtn(BuildContext context, IconData icon, String label, Color color, VoidCallback onTap) {
    return Column(
      children: [
        InkWell(
          onTap: onTap, // Hành động khi chạm vào nút
          borderRadius: BorderRadius.circular(18), // Bo góc hiệu ứng gợn sóng (Ripple effect)
          child: Ink(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12), // Màu nền mờ nhẹ
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
      ],
    );
  }

  // 4. Theo dõi Ngân sách (Thanh tiến trình)
  Widget _buildBudgetProgress(MoneyController controller) {
    // Giả sử hạn mức chi tiêu tháng này là 15 triệu
    double limit = 15000000;
    double progress = controller.totalExpense / limit;
    if (progress > 1.0) progress = 1.0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Tổng chi tiêu", style: TextStyle(fontWeight: FontWeight.bold)),
              Text("${(progress * 100).toStringAsFixed(1)}%", 
                style: TextStyle(color: progress > 0.8 ? Colors.red : Colors.orange, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(progress > 0.8 ? Colors.red : Colors.orange),
            ),
          ),
        ],
      ),
    );
  }

  // 5. Danh sách giao dịch
  Widget _buildRecentTransactions(MoneyController controller, NumberFormat fmt) {
  // Thay vì dùng controller.transactions, ta dùng danh sách đã lọc theo tháng
  final transactions = controller.filteredTransactions;

  if (transactions.isEmpty) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 30),
      child: Center(
        child: Text("Không có giao dịch trong tháng này", style: TextStyle(color: Colors.grey)),
      ),
    );
  }

  return ListView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: transactions.length,
    itemBuilder: (context, index) {
      final tx = transactions[index];

      // Bọc Dismissible ở ngoài cùng để vuốt xóa
      return Dismissible(
        key: Key(tx.id), // Key là bắt buộc và duy nhất
        direction: DismissDirection.endToStart, // Vuốt từ phải sang trái
        background: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.redAccent,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          child: const Icon(Icons.delete_forever, color: Colors.white, size: 28),
        ),
        onDismissed: (direction) {
          // Gọi hàm xóa trong controller
          controller.removeTransaction(tx.id);
          
          // Thông báo cho user
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Đã xóa giao dịch ${tx.title}")),
          );
        },
        child: Card(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: tx.type == TransactionType.income ? Colors.green[50] : Colors.red[50],
              child: Icon(
                tx.type == TransactionType.income ? Icons.add_circle_outline : Icons.remove_circle_outline,
                color: tx.type == TransactionType.income ? Colors.green : Colors.red,
              ),
            ),
            title: Text(tx.title, style: const TextStyle(fontWeight: FontWeight.bold)),
            // Hiển thị thêm Danh mục và Ngày tháng
            subtitle: Text("${tx.category} • ${DateFormat('dd/MM HH:mm').format(tx.date)}"),
            trailing: Text(
              "${tx.type == TransactionType.income ? '+' : '-'}${fmt.format(tx.amount)}",
              style: TextStyle(
                color: tx.type == TransactionType.income ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
      );
    },
  );
}

  // Helpers UI
  Widget _buildSectionHeader(String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 25, 20, 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          TextButton(onPressed: onTap, child: const Text("Xem tất cả")),
        ],
      ),
    );
  }

}