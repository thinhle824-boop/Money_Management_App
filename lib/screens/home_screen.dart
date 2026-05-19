import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; 
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'edit_transaction_screen.dart';
import '../providers/category_provider.dart';
import '../providers/theme_provider.dart';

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
  final TextEditingController _newCategoryController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Khởi tạo danh sách từ mock data khi màn hình vừa mở
      WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryProvider>().fetchCategories();
    });
  }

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

  final List<IconData> availableIcons = [
  Icons.fastfood, Icons.shopping_cart, Icons.directions_car, Icons.house,
  Icons.medical_services, Icons.sports_esports, Icons.flight, Icons.fitness_center,
  Icons.school, Icons.card_giftcard, Icons.payments, Icons.work,
  Icons.trending_up, Icons.coffee, Icons.pets, Icons.build,
];

final List<Color> availableColors = [
  Colors.red, Colors.pink, Colors.purple, Colors.deepPurple,
  Colors.indigo, Colors.blue, Colors.lightBlue, Colors.cyan,
  Colors.teal, Colors.green, Colors.lightGreen, Colors.lime,
  Colors.yellow, Colors.amber, Colors.orange, Colors.deepOrange,
  Colors.brown, Colors.grey, Colors.blueGrey, Colors.black,
];

  void _showCategoryManager() {
  IconData selectedIcon = Icons.star; // Icon mặc định
  Color selectedColor = Colors.blue; // Màu mặc định

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (context) => StatefulBuilder(
      builder: (context, setModalState) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 20, left: 20, right: 20
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Thêm danh mục mới', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            
            // Ô nhập tên & Xem trước (Preview)
            TextField(
              controller: _newCategoryController,
              decoration: InputDecoration(
                hintText: 'Tên danh mục...',
                // Icon xem trước sẽ đổi cả hình dáng VÀ màu sắc khi bạn chọn ở dưới
                prefixIcon: Icon(selectedIcon, color: selectedColor), 
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 20),

            // --- PHẦN CHỌN MÀU SẮC ---
            const Text('Chọn màu sắc:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            SizedBox(
              height: 45,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: availableColors.length,
                itemBuilder: (context, index) {
                  final color = availableColors[index];
                  bool isSelected = selectedColor == color;
                  return GestureDetector(
                    onTap: () => setModalState(() => selectedColor = color),
                    child: Container(
                      width: 45,
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? Colors.black : Colors.transparent,
                          width: 3,
                        ),
                        // Thêm hiệu ứng đổ bóng cho màu đang chọn
                        boxShadow: isSelected ? [BoxShadow(color: color.withOpacity(0.5), blurRadius: 5)] : [],
                      ),
                      child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            
            // --- PHẦN CHỌN ICON (Giữ nguyên logic cũ nhưng cập nhật màu) ---
            const Text('Chọn Icon:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            SizedBox(
              height: 180,
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5, // Tăng lên 5 cho gọn
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: availableIcons.length,
                itemBuilder: (context, index) {
                  final icon = availableIcons[index];
                  bool isSelected = selectedIcon == icon;
                  return GestureDetector(
                    onTap: () => setModalState(() => selectedIcon = icon),
                    child: Container(
                      decoration: BoxDecoration(
                        // Khi chọn icon, nó sẽ hiện màu đang chọn ở nền mờ
                        color: isSelected ? selectedColor.withOpacity(0.2) : Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isSelected ? selectedColor : Colors.transparent, width: 2),
                      ),
                      child: Icon(icon, color: isSelected ? selectedColor : Colors.grey[600]),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            
            // Nút Xác nhận
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isExpense ? Colors.red : Colors.green,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  final name = _newCategoryController.text.trim();
                  if (name.isNotEmpty) {
                    final newCat = CategoryModel(
                      name: name,
                      icon: selectedIcon,
                      color: selectedColor, // Lưu màu sắc đã chọn vào DB
                      isExpense: isExpense,
                    );
                    context.read<CategoryProvider>().addCategory(newCat);
                    _newCategoryController.clear();
                    Navigator.pop(context);
                  }
                },
                child: const Text('Xác nhận thêm', style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    ),
  );
}

  void _saveData() {
  if (_amountController.text.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Vui lòng nhập số tiền!'), backgroundColor: Colors.orange),
    );
    return;
  }
  final categoryProvider = context.read<CategoryProvider>();
    final currentCategories = isExpense ? categoryProvider.expenseCategories : categoryProvider.incomeCategories;
    
    final selectedCategory = currentCategories[selectedCategoryIndex];
    
    String cleanAmount = _amountController.text.replaceAll(',', '');
    double finalAmount = double.tryParse(cleanAmount) ?? 0.0;
  final newTransaction = TransactionModel(
    title: _noteController.text.isEmpty ? selectedCategory.name : _noteController.text,
    amount: finalAmount,
    date: _selectedDate,
    categoryName: selectedCategory.name,
    isExpense: isExpense,
  );
  context.read<TransactionProvider>().addTransaction(newTransaction);
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Đã lưu giao dịch thành công!'), backgroundColor: Colors.green),
  );
  _amountController.clear();
  _noteController.clear();
  FocusScope.of(context).unfocus(); // Đóng bàn phím
}

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final transactions = provider.transactions;
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(),
      body: SafeArea(
        child: provider.isLoading 
          ? const Center(child: CircularProgressIndicator()) 
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    _buildInputForm(),
                    const SizedBox(height: 24),
                    _buildCategoryGrid(),
                    const SizedBox(height: 32),
                    _buildPrimaryActionButton(),
                    const SizedBox(height: 32),
                    _buildTransactionHeader(),
                    const SizedBox(height: 12),
                    _buildTransactionList(transactions),
                  ],
                ),
              ),
            ),
      ),
    );
  }

  Widget _buildTransactionHeader() {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text('Giao dịch gần đây', style: TextStyle(fontWeight: FontWeight.bold)),
        TextButton(
          onPressed: () => Navigator.pushNamed(context, '/calendar'), // Hoặc màn hình tất cả giao dịch
          child: const Text('Xem tất cả'),
        )
      ],
    ),
  );
}

  Widget _buildTransactionList(List<TransactionModel> transactions) {
  if (transactions.isEmpty) {
    return const Center(child: Text('Chưa có giao dịch nào', style: TextStyle(color: Colors.grey)));
  }
  
  return ListView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: transactions.length > 5 ? 5 : transactions.length,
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
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${tx.isExpense ? "-" : "+"}${NumberFormat('#,###').format(tx.amount)} đ',
                style: TextStyle(
                  color: tx.isExpense ? Colors.red : Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 4), // Thu nhỏ khoảng cách lại một chút cho đẹp
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 20, color: Colors.blueGrey),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditTransactionScreen(transaction: tx),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ); // Đóng Card
    }, // Đóng itemBuilder
  ); // Đóng ListView
}

  // ... (Các hàm _buildAppBar, _buildToggleBtn, _buildInputForm, _buildCategoryGrid, _buildPrimaryActionButton giữ nguyên nội dung nhưng _buildPrimaryActionButton gọi _saveData đã được cập nhật)

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: context.watch<ThemeProvider>().primaryColor,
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
  inputFormatters: [
    FilteringTextInputFormatter.digitsOnly, 
    CurrencyInputFormatter() // <--- THÊM DÒNG NÀY VÀO ĐÂY
  ],
  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
  decoration: const InputDecoration(
    hintText: '0', 
    suffixText: 'đ', 
    border: InputBorder.none, 
    icon: Icon(Icons.attach_money)
  ),
),
        ],
      ),
    );
  }

  Widget _buildCategoryGrid() {
    final categoryProvider = context.watch<CategoryProvider>();
    final currentCategories = isExpense ? categoryProvider.expenseCategories : categoryProvider.incomeCategories;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: currentCategories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 1.2),
      itemBuilder: (context, index) {
        final category = currentCategories[index];
        return GestureDetector(
 onTap: () {
  if (category.name == 'Chỉnh sửa') {
    _showCategoryManager(); // Đổi từ _showAddCategoryDialog thành _showCategoryManager
  } else {
    setState(() {
      selectedCategoryIndex = index; 
    });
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


class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) return newValue;
    String cleanText = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    double value = double.parse(cleanText);
    final formatter = NumberFormat('#,###', 'en_US');
    String newText = formatter.format(value);
    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}