import 'package:flutter/material.dart';

class BillScreen extends StatelessWidget {
  const BillScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Thanh toán hóa đơn")),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          _billTile(Icons.flash_on, "Tiền điện", "Kỳ tháng 5/2026"),
          _billTile(Icons.water_drop, "Tiền nước", "Đã thanh toán", isPaid: true),
          _billTile(Icons.wifi, "Internet", "Kỳ tháng 5/2026"),
        ],
      ),
    );
  }

  Widget _billTile(IconData icon, String title, String sub, {bool isPaid = false}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: Colors.blue.withOpacity(0.1), child: Icon(icon, color: Colors.blue)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(sub),
        trailing: isPaid 
          ? const Icon(Icons.check_circle, color: Colors.green)
          : const Text("Thanh toán ngay", style: TextStyle(color: Color(0xFF2D62ED))),
      ),
    );
  }
}