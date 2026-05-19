import 'package:flutter/material.dart';
import 'basic_settings_screen.dart';
import 'ThemeColorScreen.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import 'app_icon_screen.dart';
import 'help_screen.dart';
import 'app_info_screen.dart';
import 'LanguageScreen.dart';
import 'CurrencyScreen.dart';

class OtherScreen extends StatefulWidget {
  const OtherScreen({super.key});

  @override
  State<OtherScreen> createState() => _OtherScreenState();
}

class _OtherScreenState extends State<OtherScreen> {

void _showPremiumSubscription(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon vương miện hoặc Premium
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.workspace_premium_rounded, color: Colors.amber, size: 50),
          ),
          const SizedBox(height: 16),
          const Text(
            'Nâng cấp Premium',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Mở khóa các tính năng tuyệt vời nhất để quản lý tài chính hiệu quả hơn.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          
          // Danh sách quyền lợi
          _buildPremiumFeature(Icons.cloud_done, 'Sao lưu & Đồng bộ iCloud không giới hạn'),
          _buildPremiumFeature(Icons.do_not_disturb, 'Gỡ bỏ hoàn toàn quảng cáo'),
          _buildPremiumFeature(Icons.security, 'Khóa ứng dụng bằng FaceID/Vân tay'),
          _buildPremiumFeature(Icons.analytics, 'Báo cáo chuyên sâu theo tháng/năm'),
          
          const SizedBox(height: 32),
          
          // Nút hành động
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber[700],
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              onPressed: () {
                // Xử lý thanh toán ở đây
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đang kết nối đến cổng thanh toán...')),
                );
              },
              child: const Text(
                'Bắt đầu dùng thử (99.000đ/năm)',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Để sau', style: TextStyle(color: Colors.grey)),
          ),
          const SizedBox(height: 10),
        ],
      ),
    ),
  );
}

// Widget phụ hỗ trợ vẽ dòng tính năng Premium
Widget _buildPremiumFeature(IconData icon, String text) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Icon(icon, color: Colors.green, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildGroupCard([
              _buildListTile(Icons.settings_outlined, 'Cài đặt cơ bản', onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const BasicSettingsScreen()),
    );
  },),
              _buildListTile(Icons.cloud_sync_outlined, 'Sao lưu & đồng bộ iCloud', onTap: () => _showPremiumSubscription(context),),
              _buildListTile(Icons.workspace_premium_outlined, 'Dịch vụ Premium', trailingIcon: Icons.stars, trailingColor: Colors.amber, onTap: () => _showPremiumSubscription(context),),
            ], 'Cài đặt & Dịch vụ'),
            
            _buildGroupCard([
              _buildListTile(Icons.account_balance_wallet_outlined, 'Thêm hoặc chỉnh sửa tài khoản', onTap: () => _showPremiumSubscription(context),),
            ], 'Quản lý Tài khoản'),

            _buildGroupCard([
              _buildListTile(Icons.palette_outlined, 'Thay đổi màu chủ đề', onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ThemeColorScreen()),
    );
  },
  ),
              _buildListTile(Icons.app_shortcut_rounded, 'Thay đổi biểu tượng ứng dụng', onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AppIconScreen()),
    );
  },
  ),
            ], 'Giao diện'),

            _buildGroupCard([
              _buildListTile(Icons.file_upload_outlined, 'Xuất dữ liệu ra file', onTap: () => _showPremiumSubscription(context),),
            ], 'Dữ liệu'),

            _buildGroupCard([
              _buildListTile(Icons.help_outline_rounded, 'Trợ giúp', onTap: () {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const HelpScreen()));
  },),
              _buildListTile(Icons.info_outline_rounded, 'Thông tin ứng dụng', onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AppInfoScreen()),
    );
  },),
              _buildListTile(Icons.language_rounded, 'Ngôn ngữ', onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LanguageScreen()),
    );
  },),
              _buildListTile(Icons.monetization_on_outlined, 'Đơn vị tiền tệ', onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CurrencyScreen()),
    );
  },),
            ], 'Thông tin'),

            _buildEcosystemList(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: context.watch<ThemeProvider>().primaryColor,
      elevation: 0,
      centerTitle: true,
      title: const Text(
        'Khác',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      actions: [
        TextButton(
          onPressed:() {
      Navigator.push(context, MaterialPageRoute(builder: (context) => const HelpScreen()));
    },
          child: const Text('Trợ giúp', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildGroupCard(List<Widget> children, String? title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(left: 20, bottom: 8, top: 16),
            child: Text(
              title.toUpperCase(),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  // --- 4. CẬP NHẬT: Thêm tham số onTap vào _buildListTile ---
  Widget _buildListTile(IconData icon, String title, {IconData? trailingIcon, Color? trailingColor, VoidCallback? onTap}) {
    return ListTile(
      leading: Icon(icon, color: Colors.teal[700], size: 22),
      title: Text(title, style: const TextStyle(fontSize: 15, color: Colors.black87)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingIcon != null) Icon(trailingIcon, color: trailingColor ?? Colors.grey, size: 20),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
        ],
      ),
      onTap: onTap, // Sử dụng hàm được truyền vào
    );
  }

  // --- 5. Hệ sinh thái ứng dụng ---
  Widget _buildEcosystemList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 20, top: 24, bottom: 8),
          child: Text(
            'CHUỖI ỨNG DỤNG ĐƠN GIẢN',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              _buildListTile(Icons.calendar_today_rounded, 'Lịch tiện ích', onTap: () =>  _showPremiumSubscription(context),),
              const Divider(height: 1, indent: 55),
              _buildListTile(Icons.book_rounded, 'Nhật ký', onTap: () =>  _showPremiumSubscription(context),),
              const Divider(height: 1, indent: 55),
              _buildListTile(Icons.directions_walk_rounded, 'Đếm bước chân', onTap: () =>  _showPremiumSubscription(context),),
            ],
          ),
        ),
      ],
    );
  }
}