import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; // Cần thêm package này để mở link/email

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  // Hàm hỗ trợ mở liên kết (Email, Web, App)
  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Không thể mở liên kết: $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Trợ giúp & Liên hệ', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const CircleAvatar(
              radius: 50,
              backgroundColor: Colors.teal,
              child: Icon(Icons.support_agent_rounded, size: 60, color: Colors.white),
            ),
            const SizedBox(height: 16),
            const Text(
              'Chúng tôi có thể giúp gì cho bạn?',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Đội ngũ Admin sẽ phản hồi bạn trong vòng 24h.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 30),

            // Các nút liên hệ
            _buildContactCard(
              context,
              icon: Icons.email_outlined,
              title: 'Gửi Email cho Admin',
              subtitle: 'support@maximumapp.com',
              color: Colors.blue,
              onTap: () => _launchURL('mailto:support@maximumapp.com?subject=Hỗ trợ App'),
            ),
            const SizedBox(height: 12),
            _buildContactCard(
              context,
              icon: Icons.chat_bubble_outline_rounded,
              title: 'Chat qua Zalo / Telegram',
              subtitle: 'Phản hồi nhanh nhất',
              color: Colors.teal,
              onTap: () => _launchURL('https://zalo.me/sdt_cua_ban'), // Thay bằng link thật
            ),
            const SizedBox(height: 12),
            _buildContactCard(
              context,
              icon: Icons.facebook_outlined,
              title: 'Fanpage Facebook',
              subtitle: 'Cập nhật tin tức mới nhất',
              color: Colors.indigo,
              onTap: () => _launchURL('https://facebook.com/maximumapp'),
            ),
            
            const SizedBox(height: 40),
            const Text(
              'Cảm ơn bạn đã tin dùng Maximum!',
              style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard(BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      ),
    );
  }
}