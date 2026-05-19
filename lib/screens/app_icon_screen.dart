import 'package:flutter/material.dart';

class AppIconScreen extends StatefulWidget {
  const AppIconScreen({super.key});

  @override
  State<AppIconScreen> createState() => _AppIconScreenState();
}

class _AppIconScreenState extends State<AppIconScreen> {
  // Giả sử icon hiện tại là 'default'
  String selectedIcon = 'default';

  final List<Map<String, dynamic>> iconOptions = [
    {'id': 'default', 'name': 'Classic Teal', 'color': Colors.teal},
    {'id': 'dark', 'name': 'Midnight Dark', 'color': Colors.black},
    {'id': 'gold', 'name': 'Premium Gold', 'color': Colors.amber},
    {'id': 'pink', 'name': 'Sweet Pink', 'color': Colors.pink},
    {'id': 'blue', 'name': 'Ocean Blue', 'color': Colors.blue},
    {'id': 'sunset', 'name': 'Sunset Orange', 'color': Colors.orange},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Biểu tượng ứng dụng', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 30),
          // Khu vực xem trước Icon lớn
          Center(
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: iconOptions.firstWhere((e) => e['id'] == selectedIcon)['color'],
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  )
                ],
              ),
              child: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 50),
            ),
          ),
          const SizedBox(height: 10),
          const Text('Xem trước biểu tượng', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 40),

          // Danh sách lựa chọn
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: ListView.separated(
                padding: const EdgeInsets.only(top: 20),
                itemCount: iconOptions.length,
                separatorBuilder: (context, index) => const Divider(),
                itemBuilder: (context, index) {
                  final item = iconOptions[index];
                  bool isSelected = selectedIcon == item['id'];

                  return ListTile(
                    onTap: () {
                      setState(() => selectedIcon = item['id']);
                      // Sau này sẽ gọi logic đổi icon hệ thống ở đây
                    },
                    leading: Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        color: item['color'],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 24),
                    ),
                    title: Text(
                      item['name'],
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    trailing: isSelected 
                      ? const Icon(Icons.check_circle, color: Colors.teal) 
                      : const Icon(Icons.circle_outlined, color: Colors.grey),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}