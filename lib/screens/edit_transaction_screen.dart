import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';

class EditTransactionScreen extends StatefulWidget {
  final TransactionModel transaction;

  const EditTransactionScreen({super.key, required this.transaction});

  @override
  State<EditTransactionScreen> createState() => _EditTransactionScreenState();
}

class _EditTransactionScreenState extends State<EditTransactionScreen> {
  late TextEditingController _amountController;
  late TextEditingController _titleController;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    // Đổ dữ liệu cũ vào các ô nhập
    _amountController = TextEditingController(
      text: NumberFormat('#,###').format(widget.transaction.amount),
    );
    _titleController = TextEditingController(text: widget.transaction.title);
    _selectedDate = widget.transaction.date;
  }

  void _submitData() {
    final enteredAmount = double.tryParse(_amountController.text.replaceAll(',', ''));
    if (enteredAmount == null || enteredAmount <= 0) return;

    final updatedTx = TransactionModel(
      id: widget.transaction.id, // Giữ nguyên ID để cập nhật đúng dòng trong DB
      title: _titleController.text,
      amount: enteredAmount,
      date: _selectedDate,
      categoryName: widget.transaction.categoryName,
      isExpense: widget.transaction.isExpense,
    );

    context.read<TransactionProvider>().updateTransaction(updatedTx);
    Navigator.pop(context); // Quay lại sau khi sửa xong
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chỉnh sửa giao dịch'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () {
              // Thêm logic xác nhận xóa nếu muốn
              context.read<TransactionProvider>().deleteTransaction(widget.transaction.id!);
              Navigator.pop(context);
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Số tiền'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Ghi chú'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submitData,
              child: const Text('Lưu thay đổi'),
            )
          ],
        ),
      ),
    );
  }
}