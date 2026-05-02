import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/money_controller.dart';
import '../models/transaction.dart';
import 'home_screen.dart';
import 'analytics_screen.dart';
import 'wallet_screen.dart';
import 'profile_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;
  String selectedCategory = 'Ăn uống';
final categories = ['Ăn uống', 'Di chuyển', 'Mua sắm', 'Lương', 'Khác'];

  final List<Widget> _pages = [
    const HomeScreen(),
    const AnalyticsScreen(),
    const WalletScreen(),
    const ProfileScreen(),
  ];

  // --- ĐƯA HÀM NÀY VÀO ĐÂY ---
  void _showAddTransaction(BuildContext context, MoneyController controller, TransactionType type) {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    // Lấy controller từ Provider
    final controller = Provider.of<MoneyController>(context, listen: false);
    String selectedCategory = 'Ăn uống';
  final categories = ['Ăn uống', 'Di chuyển', 'Mua sắm', 'Lương', 'Khác'];

    showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (bottomSheetContext) {
      // Sử dụng StatefulBuilder để khi chọn Dropdown, chữ trên màn hình sẽ đổi ngay lập tức
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 20,
              right: 20,
              top: 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type == TransactionType.income ? "Thêm khoản thu" : "Thêm khoản chi",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Tiêu đề (VD: Ăn trưa, Tiền lương...)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Số tiền (₫)'),
                ),
                const SizedBox(height: 15),

                // --- 2. THÊM WIDGET DROPDOWN VÀO ĐÂY (TRÊN NÚT BẤM) ---
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(labelText: 'Danh mục'),
                  items: categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() { // Sử dụng setState này để cập nhật giao diện Dropdown
                        selectedCategory = val;
                      });
                    }
                  },
                ),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: type == TransactionType.income ? Colors.green : Colors.redAccent,
                    ),
                    onPressed: () async {
                      final title = titleController.text;
                      final amount = double.tryParse(amountController.text) ?? 0;

                      if (title.isNotEmpty && amount > 0) {
                        // Gọi hàm addTransaction với đầy đủ 4 tham số
                        await controller.addTransaction(title, amount, type, selectedCategory);
                        Navigator.pop(bottomSheetContext);
                      }
                    },
                    child: const Text("Lưu giao dịch", style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      );
    },
  );
  }

  @override
  Widget build(BuildContext context) {
    final moneyController = Provider.of<MoneyController>(context);
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavButton(Icons.home_filled, 0),
              _buildNavButton(Icons.bar_chart_rounded, 1),
              const SizedBox(width: 40), // Khe hở cho nút FAB
              _buildNavButton(Icons.account_balance_wallet_rounded, 2),
              _buildNavButton(Icons.person_rounded, 3),
            ],
          ),
        ),
      ),
      // --- GỌI HÀM Ở ĐÂY ---
      floatingActionButton: FloatingActionButton(
  backgroundColor: const Color(0xFF2D62ED),
  elevation: 4,
  shape: const CircleBorder(), // Giúp nút tròn đều đẹp mắt
  onPressed: () {
    // Hiển thị một BottomSheet nhỏ để chọn loại giao dịch
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Chọn loại giao dịch",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.greenAccent,
                    child: Icon(Icons.add, color: Colors.green),
                  ),
                  title: const Text("Thêm khoản thu (Thu nhập, lương...)", style: TextStyle(fontWeight: FontWeight.w500)),
                  onTap: () {
                    Navigator.pop(bottomSheetContext); // Đóng menu chọn
                    // Mở trang nhập Khoản thu
                    _showAddTransaction(context, moneyController, TransactionType.income);
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.redAccent,
                    child: Icon(Icons.remove, color: Colors.white),
                  ),
                  title: const Text("Thêm khoản chi (Ăn uống, mua sắm...)", style: TextStyle(fontWeight: FontWeight.w500)),
                  onTap: () {
                    Navigator.pop(bottomSheetContext); // Đóng menu chọn
                    // Mở trang nhập Khoản chi
                    _showAddTransaction(context, moneyController, TransactionType.expense);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  },
  child: const Icon(Icons.add, color: Colors.white, size: 30),
),
floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildNavButton(IconData icon, int index) {
    bool isSelected = _selectedIndex == index;
    return IconButton(
      icon: Icon(icon, color: isSelected ? const Color(0xFF2D62ED) : Colors.grey),
      onPressed: () => setState(() => _selectedIndex = index),
    );
  }
}