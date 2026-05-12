import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../models/transaction_model.dart';

class CategoryDetailScreen extends StatelessWidget {
  final String name; // Tên danh mục được truyền từ ReportScreen

  const CategoryDetailScreen({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    
    // Lọc danh sách giao dịch chỉ thuộc danh mục này
    final filteredTransactions = provider.transactions
        .where((tx) => tx.categoryName == name)
        .toList();

    // Tính tổng tiền của danh mục này
    double total = filteredTransactions.fold(0, (sum, item) => sum + item.amount);

    return Scaffold(
      appBar: AppBar(
        title: Text('Chi tiết: $name'),
        backgroundColor: Colors.teal[400],
      ),
      body: Column(
        children: [
          // Phần tổng kết trên đầu
          _buildHeader(total),
          
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Lịch sử giao dịch',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          // Danh sách các giao dịch
          Expanded(
            child: filteredTransactions.isEmpty
                ? const Center(child: Text('Chưa có giao dịch nào cho mục này'))
                : ListView.builder(
                    itemCount: filteredTransactions.length,
                    itemBuilder: (context, index) {
                      final tx = filteredTransactions[index];
                      return _buildTransactionItem(tx);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(double total) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.teal[400],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          const Text('Tổng cộng', style: TextStyle(color: Colors.white70, fontSize: 16)),
          const SizedBox(height: 8),
          Text(
            '${NumberFormat('#,###').format(total)} đ',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(TransactionModel tx) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 0.2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: tx.isExpense ? Colors.red[50] : Colors.green[50],
          child: Icon(
            tx.isExpense ? Icons.arrow_downward : Icons.arrow_upward,
            color: tx.isExpense ? Colors.red : Colors.green,
            size: 20,
          ),
        ),
        title: Text(
          tx.title.isEmpty ? tx.categoryName : tx.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(DateFormat('dd/MM/yyyy').format(tx.date)),
        trailing: Text(
          '${tx.isExpense ? '-' : '+'}${NumberFormat('#,###').format(tx.amount)} đ',
          style: TextStyle(
            color: tx.isExpense ? Colors.red : Colors.green,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}