import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart'; // Giữ cái này

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  final List<Map<String, String>> languages = const [
    {'name': 'Tiếng Việt', 'code': 'vi', 'country': 'VN', 'flag': '🇻🇳'},
    {'name': 'English', 'code': 'en', 'country': 'US', 'flag': '🇺🇸'}, 
  ];

  @override
  Widget build(BuildContext context) {
    // LẤY LOCALE HIỆN TẠI TỪ EASY_LOCALIZATION (Thay cho Provider)
    final currentLocale = context.locale; 

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('language'.tr(), style: const TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        itemCount: languages.length,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final lang = languages[index];
          // So sánh mã code trực tiếp với locale của hệ thống easy_localization
          bool isSelected = currentLocale.languageCode == lang['code'];

          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: isSelected ? Border.all(color: Colors.teal, width: 2) : null,
            ),
            child: ListTile(
              leading: Text(lang['flag']!, style: const TextStyle(fontSize: 24)),
              title: Text(
                lang['name']!,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? Colors.teal : Colors.black87,
                ),
              ),
              trailing: isSelected 
                  ? const Icon(Icons.check_circle, color: Colors.teal) 
                  : null,
              onTap: () async {
                // ĐÂY LÀ PHẦN QUAN TRỌNG: Gọi lệnh của easy_localization để đổi ngôn ngữ
                await context.setLocale(Locale(lang['code']!, lang['country']!));
                
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Đã đổi sang ${lang['name']}')),
                  );
                  Navigator.pop(context);
                }
              },
            ),
          );
        },
      ),
    );
  }
}