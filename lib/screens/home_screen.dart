import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // MỚI
import '../models/category_model.dart';
import '../models/transaction_model.dart'; // MỚI
import '../providers/transaction_provider.dart'; // MỚI
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isExpense = true;
  int selectedCategoryIndex = 0;
  DateTime _selectedDate = DateTime.now();

  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  // --- Logic xử lý ---

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // CẬP NHẬT: Hàm lưu dữ liệu vào SQLite qua Provider
  void _saveData() {
    if (_amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập số tiền!'), backgroundColor: Colors.orange),
      );
      return;
    }

    // Lấy tên hạng mục từ danh sách mock dựa trên index đang chọn
    final currentCategories = isExpense ? mockExpenseCategories : mockIncomeCategories;
    final selectedCategoryName = currentCategories[selectedCategoryIndex].name;

    // 1. Tạo đối tượng TransactionModel
    final newTransaction = TransactionModel(
      title: _noteController.text.isEmpty ? selectedCategoryName : _noteController.text,
      amount: double.tryParse(_amountController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0,
      date: _selectedDate,
      categoryName: selectedCategoryName,
      isExpense: isExpense,
    );

    // 2. Gọi Provider để lưu vào SQLite
    context.read<TransactionProvider>().addTransaction(newTransaction);

    // 3. Thông báo và xóa form
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã lưu giao dịch thành công!'), backgroundColor: Colors.green),
    );
    
    _amountController.clear();
    _noteController.clear();
    FocusScope.of(context).unfocus(); // Đóng bàn phím
  }

  void _showEditCategoryBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: 300,
          child: Column(
            children: [
              const Text(
                'Thêm danh mục ẩn',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 4,
                  children: [
                    _buildHiddenCategoryItem(Icons.pets, 'Thú cưng'),
                    _buildHiddenCategoryItem(Icons.redeem, 'Quà tặng'),
                    _buildHiddenCategoryItem(Icons.fitness_center, 'Thể thao'),
                    _buildHiddenCategoryItem(Icons.plumbing, 'Sửa chữa'),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHiddenCategoryItem(IconData icon, String name) {
    return Column(
      children: [
        IconButton(
          icon: Icon(icon, color: Colors.blue),
          onPressed: () {
            // Logic khi chọn danh mục ẩn có thể thêm ở đây
            Navigator.pop(context);
          },
        ),
        Text(name, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  // ... (Giữ nguyên hàm _showEditCategoryBottomSheet và _buildHiddenCategoryItem)

  // --- Giao diện chính ---

  @override
  Widget build(BuildContext context) {
    // MỚI: Lắng nghe Provider
    final provider = context.watch<TransactionProvider>();
    final transactions = provider.transactions;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(),
      body: SafeArea(
        child: provider.isLoading 
          ? const Center(child: CircularProgressIndicator()) // Hiện loading khi DB đang mở
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // MỚI: Hiển thị số dư thực tế
                  
                    
                    const SizedBox(height: 24),
                    _buildInputForm(),
                    const SizedBox(height: 24),
                    _buildCategoryGrid(),
                    const SizedBox(height: 32),
                    _buildPrimaryActionButton(),

                    const SizedBox(height: 32),
                    // MỚI: Hiển thị lịch sử giao dịch bên dưới form
                    const Text('GIAO DỊCH GẦN ĐÂY', 
                      style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    _buildTransactionList(transactions),
                  ],
                ),
              ),
            ),
      ),
    );
  }

  // MỚI: Widget hiển thị số dư
  

  

  // MỚI: Widget hiển thị danh sách lịch sử từ SQLite
  Widget _buildTransactionList(List<TransactionModel> transactions) {
    if (transactions.isEmpty) {
      return const Center(child: Text('Chưa có giao dịch nào', style: TextStyle(color: Colors.grey)));
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transactions.length > 5 ? 5 : transactions.length, // Hiện 5 cái gần nhất ở Home
      itemBuilder: (context, index) {
        final tx = transactions[index];
        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: tx.isExpense ? Colors.red[50] : Colors.green[50],
              child: Icon(tx.isExpense ? Icons.remove : Icons.add, 
                color: tx.isExpense ? Colors.red : Colors.green),
            ),
            title: Text(tx.categoryName, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(DateFormat('dd/MM').format(tx.date) + (tx.title.isNotEmpty ? ' • ${tx.title}' : '')),
            trailing: Text(
              '${tx.isExpense ? "-" : "+"}${NumberFormat('#,###').format(tx.amount)} đ',
              style: TextStyle(
                color: tx.isExpense ? Colors.red : Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  // ... (Các hàm _buildAppBar, _buildToggleBtn, _buildInputForm, _buildCategoryGrid, _buildPrimaryActionButton giữ nguyên nội dung nhưng _buildPrimaryActionButton gọi _saveData đã được cập nhật)

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.teal[400],
      elevation: 0,
      centerTitle: true,
      title: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildToggleBtn('Tiền chi', isExpense),
            _buildToggleBtn('Tiền thu', !isExpense),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleBtn(String text, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          isExpense = text == 'Tiền chi';
          selectedCategoryIndex = 0; 
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? (isExpense ? Colors.red : Colors.green) : Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildInputForm() {
    return Container(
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
              IconButton(
                icon: const Icon(Icons.chevron_left), 
                onPressed: () => setState(() => _selectedDate = _selectedDate.subtract(const Duration(days: 1)))
              ),
              InkWell(
                onTap: () => _selectDate(context),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 16, color: Colors.blue),
                    const SizedBox(width: 8),
                    Text(
                      DateFormat('dd/MM/yyyy').format(_selectedDate),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right), 
                onPressed: () => setState(() => _selectedDate = _selectedDate.add(const Duration(days: 1)))
              ),
            ],
          ),
          const Divider(),
          TextField(
            controller: _noteController,
            decoration: const InputDecoration(hintText: 'Ghi chú', border: InputBorder.none, icon: Icon(Icons.notes)),
          ),
          const Divider(),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            decoration: const InputDecoration(hintText: '0', suffixText: 'đ', border: InputBorder.none, icon: Icon(Icons.attach_money)),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryGrid() {
    final currentCategories = isExpense ? mockExpenseCategories : mockIncomeCategories;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: currentCategories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 1.2),
      itemBuilder: (context, index) {
        final category = currentCategories[index];
        final isEditBtn = index == currentCategories.length - 1;
        
        return GestureDetector(
          onTap: () {
            if (isEditBtn) {
              _showEditCategoryBottomSheet();
            } else {
              setState(() => selectedCategoryIndex = index);
            }
          },
          child: Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: selectedCategoryIndex == index ? category.color.withOpacity(0.1) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: selectedCategoryIndex == index ? category.color : Colors.transparent),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(category.icon, color: category.color),
                Text(category.name, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPrimaryActionButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: isExpense ? Colors.red : Colors.green,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        onPressed: _saveData, // Đã được cập nhật logic Provider ở trên
        child: Text(isExpense ? 'Nhập khoản chi' : 'Nhập khoản thu', 
          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }
}