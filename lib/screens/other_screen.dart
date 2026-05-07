import 'package:flutter/material.dart';

class OtherScreen extends StatefulWidget {
  const OtherScreen({super.key});

  @override
  State<OtherScreen> createState() => _OtherScreenState();
}

class _OtherScreenState extends State<OtherScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildSearchBar(),
            _buildGroupCard([
              _buildListTile(Icons.settings_outlined, 'Cài đặt cơ bản'),
              _buildListTile(Icons.cloud_sync_outlined, 'Sao lưu & đồng bộ iCloud'),
              _buildListTile(Icons.workspace_premium_outlined, 'Dịch vụ Premium', trailingIcon: Icons.stars, trailingColor: Colors.amber),
              _buildListTile(Icons.history_outlined, 'Thiết lập thu/chi định kỳ'),
            ], 'Cài đặt & Dịch vụ'),
            
            _buildGroupCard([
              _buildListTile(Icons.menu_book_rounded, 'Sổ Kế Toán', trailingIcon: Icons.check_circle_rounded, trailingColor: Colors.green),
              _buildListTile(Icons.account_balance_wallet_outlined, 'Thêm hoặc chỉnh sửa tài khoản'),
            ], 'Quản lý Tài khoản'),

            _buildGroupCard([
              _buildListTile(Icons.palette_outlined, 'Thay đổi màu chủ đề'),
              _buildListTile(Icons.app_shortcut_rounded, 'Thay đổi biểu tượng ứng dụng'),
            ], 'Giao diện'),

            _buildGroupCard([
              _buildListTile(Icons.analytics_outlined, 'Báo cáo theo năm'),
              _buildListTile(Icons.all_inbox_rounded, 'Báo cáo toàn kỳ'),
              _buildListTile(Icons.category_outlined, 'Báo cáo theo danh mục'),
              _buildListTile(Icons.compare_arrows_rounded, 'Thay đổi số dư'),
            ], 'Báo cáo Chuyên sâu'),

            _buildGroupCard([
              _buildListTile(Icons.file_upload_outlined, 'Xuất dữ liệu ra file'),
              _buildListTile(Icons.backup_outlined, 'Sao lưu dự phòng'),
            ], 'Dữ liệu'),

            _buildGroupCard([
              _buildListTile(Icons.help_outline_rounded, 'Trợ giúp'),
              _buildListTile(Icons.info_outline_rounded, 'Thông tin ứng dụng'),
              _buildListTile(Icons.language_rounded, 'Ngôn ngữ'),
              _buildListTile(Icons.monetization_on_outlined, 'Đơn vị tiền tệ'),
            ], 'Thông tin'),

            _buildEcosystemList(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // --- 1. Thanh tiêu đề (Header) ---
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.teal[400], // Xanh mint nhạt
      elevation: 0,
      centerTitle: true,
      title: const Text(
        'Khác',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      actions: [
        TextButton(
          onPressed: () {},
          child: const Text('Trợ giúp', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  // --- 2. Widget Tìm kiếm ---
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Tìm kiếm giao dịch',
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
        ),
      ),
    );
  }

  // --- 3. Widget Thẻ nhóm (Group Card) ---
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

  // --- 4. Widget Dòng tính năng (ListTile) ---
  Widget _buildListTile(IconData icon, String title, {IconData? trailingIcon, Color? trailingColor}) {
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
      onTap: () {},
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
              _buildListTile(Icons.calendar_today_rounded, 'Lịch tiện ích'),
              const Divider(height: 1, indent: 55),
              _buildListTile(Icons.book_rounded, 'Nhật ký'),
              const Divider(height: 1, indent: 55),
              _buildListTile(Icons.directions_walk_rounded, 'Đếm bước chân'),
            ],
          ),
        ),
      ],
    );
  }
}