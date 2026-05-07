import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../models/transaction_model.dart';

class EditTransactionScreen extends StatefulWidget {
  final TransactionModel transactionData;

  const EditTransactionScreen({super.key, required this.transactionData});

  @override
  State<EditTransactionScreen> createState() => _EditTransactionScreenState();
}

class _EditTransactionScreenState extends State<EditTransactionScreen> {
  late TextEditingController _amountController;
  late TextEditingController _noteController;
  late bool isExpense;
  late DateTime _selectedDate;

  void _deleteTransaction() {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Xác nhận xóa?'),
      content: const Text('Bạn có chắc chắn muốn xóa giao dịch này không?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('HỦY')),
        TextButton(
          onPressed: () {
            context.read<TransactionProvider>().deleteTransaction(widget.transactionData.id!);
            Navigator.pop(context); // Đóng dialog
            Navigator.pop(context); // Quay lại màn hình trước đó
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Đã xóa giao dịch'), backgroundColor: Colors.red),
            );
          },
          child: const Text('XÓA', style: TextStyle(color: Colors.red)),
        ),
      ],
    ),
  );
}

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(text: widget.transactionData.amount.toInt().toString());
    _noteController = TextEditingController(text: widget.transactionData.title);
    isExpense = widget.transactionData.isExpense;
    _selectedDate = widget.transactionData.date; // Trong thực tế nên truyền ngày từ dữ liệu gốc
  }

  void _saveChanges() {
    final double? amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Số tiền không hợp lệ!'), backgroundColor: Colors.orange),
      );
      return;
    }

    final updatedTx = TransactionModel(
      id: widget.transactionData.id, 
      title: _noteController.text,
      amount: double.tryParse(_amountController.text) ?? 0.0,
      date: _selectedDate,
      categoryName: widget.transactionData.categoryName,
      isExpense: isExpense,
    );
    context.read<TransactionProvider>().updateTransaction(updatedTx);
    // Logic lưu dữ liệu sau khi sửa ở đây
    Navigator.pop(context); 
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã cập nhật giao dịch!'), backgroundColor: Colors.blue),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        title: const Text('Chỉnh sửa giao dịch', style: TextStyle(fontSize: 18)),
        backgroundColor: isExpense ? Colors.red[400] : Colors.green[400],
        actions: [
          IconButton(onPressed: _saveChanges, icon: const Icon(Icons.check))
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildAmountCard(),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  _buildEditOption(Icons.notes, 'Ghi chú', _noteController),
                  const Divider(height: 1),
                  _buildDateOption(),
                ],
              ),
            ),
            const SizedBox(height: 40),
            _buildSaveButton(),
            TextButton.icon(
              onPressed: _deleteTransaction, // Gọi hàm xóa đã viết ở trên
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              label: const Text('Xóa giao dịch này', style: TextStyle(color: Colors.red)),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildAmountCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: TextField(
          controller: _amountController,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 36, 
            fontWeight: FontWeight.bold,
            color: isExpense ? Colors.red : Colors.green
          ),
          decoration: const InputDecoration(
            suffixText: 'đ',
            border: InputBorder.none,
            hintText: '0',
          ),
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: isExpense ? Colors.red : Colors.green,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 2,
        ),
        onPressed: _saveChanges,
        child: const Text('LƯU THAY ĐỔI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }

  Widget _buildEditOption(IconData icon, String label, TextEditingController controller) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: TextField(
        controller: controller,
        decoration: InputDecoration(labelText: label, border: InputBorder.none),
      ),
    );
  }

  Widget _buildDateOption() {
    return ListTile(
      leading: const Icon(Icons.calendar_today, color: Colors.blue),
      title: const Text('Ngày'),
      trailing: Text(DateFormat('dd/MM/yyyy').format(_selectedDate)),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: _selectedDate,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (picked != null) setState(() => _selectedDate = picked);
      },
    );
  }
}