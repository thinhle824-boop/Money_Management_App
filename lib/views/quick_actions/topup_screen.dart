import 'package:flutter/material.dart';

class TopupScreen extends StatelessWidget {
  const TopupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nạp tiền vào ví")),
      body: GridView.count(
        padding: const EdgeInsets.all(20),
        crossAxisCount: 2,
        mainAxisSpacing: 15,
        crossAxisSpacing: 15,
        childAspectRatio: 2,
        children: ["50.000đ", "100.000đ", "200.000đ", "500.000đ", "1.000.000đ", "Khác"].map((amount) {
          return InkWell(
            onTap: () => Navigator.pop(context),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF2D62ED)),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(amount, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2D62ED))),
            ),
          );
        }).toList(),
      ),
    );
  }
}