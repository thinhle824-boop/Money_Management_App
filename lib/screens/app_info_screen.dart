import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart'; // Để dùng tính năng giới thiệu bạn bè
import 'package:url_launcher/url_launcher.dart';

class AppInfoScreen extends StatelessWidget {
  const AppInfoScreen({super.key});

  // Hàm mở link web (Điều khoản, Chính sách)
  Future<void> _openLink(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Không thể mở link: $url';
    }
  }

  // Hàm chia sẻ ứng dụng
  void _shareApp() {
    Share.share('Check out this amazing finance app: [Link App của Maximum]');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Thông tin ứng dụng', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 30),
            // Logo App và Version
            const Icon(Icons.account_balance_wallet, size: 80, color: Colors.teal),
            const SizedBox(height: 12),
            const Text(
              'Maximum Finance',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const Text(
              'Phiên bản 1.0.0',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 30),

            // Danh sách các mục
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _buildMenuTile(
                    Icons.description_outlined,
                    'Điều khoản sử dụng',
                    onTap: () => _openLink('https://yourwebsite.com/terms'),
                  ),
                  const Divider(height: 1, indent: 55),
                  _buildMenuTile(
                    Icons.privacy_tip_outlined,
                    'Chính sách bảo mật',
                    onTap: () => _openLink('https://yourwebsite.com/privacy'),
                  ),
                  const Divider(height: 1, indent: 55),
                  _buildMenuTile(
                    Icons.analytics_outlined,
                    'Phân tích và cải tiến',
                    onTap: () {
                      // Logic để bật tắt gửi crash report hoặc điều hướng trang giải thích
                    },
                  ),
                  const Divider(height: 1, indent: 55),
                  _buildMenuTile(
                    Icons.star_rate_rounded,
                    'Viết đánh giá trên App Store',
                    onTap: () => _openLink('https://apps.apple.com/app/id_cua_ban'),
                  ),
                  const Divider(height: 1, indent: 55),
                  _buildMenuTile(
                    Icons.share_outlined,
                    'Giới thiệu ứng dụng cho bạn bè',
                    onTap: _shareApp,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            const Text(
              '© 2026 Maximum Team',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuTile(IconData icon, String title, {required VoidCallback onTap}) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[700], size: 22),
      title: Text(title, style: const TextStyle(fontSize: 15)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
      onTap: onTap,
    );
  }
}