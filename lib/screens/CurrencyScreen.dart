import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/CurrencyProvider.dart';

class CurrencyScreen extends StatelessWidget {
  const CurrencyScreen({super.key});

  final List<Map<String, String>> currencies = const [
    {'name': 'Việt Nam Đồng', 'code': 'VND', 'symbol': 'đ'},
    {'name': 'US Dollar', 'code': 'USD', 'symbol': '\$'},
    {'name': 'Euro', 'code': 'EUR', 'symbol': '€'},
    {'name': 'Japanese Yen', 'code': 'JPY', 'symbol': '¥'},
    {'name': 'British Pound', 'code': 'GBP', 'symbol': '£'},
    {'name': 'South Korean Won', 'code': 'KRW', 'symbol': '₩'},
    {'name': 'Chinese Yuan', 'code': 'CNY', 'symbol': '¥'},
  ];

  @override
  Widget build(BuildContext context) {
    final currencyProvider = context.watch<CurrencyProvider>();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Đơn vị tiền tệ', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: currencies.length,
        itemBuilder: (context, index) {
          final item = currencies[index];
          bool isSelected = currencyProvider.currencyCode == item['code'];

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: isSelected ? Border.all(color: Colors.teal, width: 2) : null,
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isSelected ? Colors.teal : Colors.grey[200],
                child: Text(
                  item['symbol']!,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(item['name']!, style: const TextStyle(fontWeight: FontWeight.w500)),
              subtitle: Text(item['code']!),
              trailing: isSelected 
                  ? const Icon(Icons.check_circle, color: Colors.teal) 
                  : null,
              onTap: () {
                currencyProvider.changeCurrency(item['symbol']!, item['code']!);
                Navigator.pop(context);
              },
            ),
          );
        },
      ),
    );
  }
}