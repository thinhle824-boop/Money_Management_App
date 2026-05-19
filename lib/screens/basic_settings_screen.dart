import 'package:flutter/material.dart';

class BasicSettingsScreen extends StatefulWidget {
  const BasicSettingsScreen({super.key});

  @override
  State<BasicSettingsScreen> createState() => _BasicSettingsScreenState();
}

class _BasicSettingsScreenState extends State<BasicSettingsScreen> {
  // Trạng thái của 2 nút gạt (Switch)
  bool _isSecurityLockEnabled = false;
  bool _isNotificationEnabled = false;

  // Hàm hiển thị Dialog cảnh báo xóa dữ liệu
  void _showDeleteDataDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
              SizedBox(width: 10),
              Text('Xác nhận xóa?', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: const Text(
            'Hành động này sẽ xóa vĩnh viễn toàn bộ giao dịch và danh mục của bạn. Bạn có chắc chắn muốn tiếp tục không?',
            style: TextStyle(fontSize: 15),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), // Đóng hộp thoại
              child: const Text('Hủy', style: TextStyle(color: Colors.grey, fontSize: 16)),
            ),
            TextButton(
              onPressed: () {
                // TODO: Gọi hàm xóa Database của bạn ở đây
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Đã xóa sạch toàn bộ dữ liệu thành công!'),
                    backgroundColor: Colors.red,
                  ),
                );
              },
              child: const Text('Xóa tất cả', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.teal[400],
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Cài đặt cơ bản',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            // KHỐI 1: Điều hướng trang thường
            _buildGroupCard([
              _buildNavigationTile(
                Icons.history_toggle_off_rounded, 
                'Chi phí cố định và thu nhập định kì',
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const RecurringTransactionsScreen()));
                },
              ),
              const Divider(height: 1, indent: 55),
              _buildNavigationTile(
                Icons.category_outlined, 
                'Thêm danh mục',
                onTap: () {
                  // Lưu ý: Thay thế 'CategoryEditScreen()' bằng tên file/màn hình chỉnh sửa của bạn nhé
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const CategoryEditPlaceholderScreen()));
                },
              ),
              const Divider(height: 1, indent: 55),
              _buildNavigationTile(
                Icons.account_balance_wallet_outlined, 
                'Thiết lập số dư ban đầu',
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const InitialBalanceScreen()));
                },
              ),
            ]),

            const SizedBox(height: 16),

            // KHỐI 2: Các nút Switch bật tắt
            _buildGroupCard([
              // Khóa bảo mật
              SwitchListTile(
                secondary: Icon(Icons.lock_outline_rounded, color: Colors.teal[700], size: 22),
                title: const Text('Khóa bảo mật', style: TextStyle(fontSize: 15, color: Colors.black87)),
                value: _isSecurityLockEnabled,
                activeColor: Colors.teal[400],
                onChanged: (bool value) {
                  setState(() {
                    _isSecurityLockEnabled = value;
                  });
                  // Nếu người dùng gạt BẬT, điều hướng đến trang cài mật khẩu
                  if (value) {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const SecurityLockScreen()));
                  }
                },
              ),
              const Divider(height: 1, indent: 55),
              // Thông báo nhắc nhở
              SwitchListTile(
                secondary: Icon(Icons.notifications_none_rounded, color: Colors.teal[700], size: 22),
                title: const Text('Thông báo nhắc nhở', style: TextStyle(fontSize: 15, color: Colors.black87)),
                value: _isNotificationEnabled,
                activeColor: Colors.teal[400],
                onChanged: (bool value) {
                  setState(() {
                    _isNotificationEnabled = value;
                  });
                  if (value) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Đã bật thông báo nhắc nhở ghi chép hàng ngày!'), duration: Duration(seconds: 1)),
                    );
                  }
                },
              ),
            ]),

            const SizedBox(height: 24),

            // KHỐI 3: Khu vực nguy hiểm (Xóa dữ liệu)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
              ),
              child: ListTile(
                leading: const Icon(Icons.delete_forever_outlined, color: Colors.red, size: 24),
                title: const Text('Xóa tất cả dữ liệu', style: TextStyle(fontSize: 15, color: Colors.red, fontWeight: FontWeight.w500)),
                trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
                onTap: _showDeleteDataDialog, // Gọi hàm mở Alert Dialog
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Widget bọc bo góc giống cấu trúc file OtherScreen cũ ---
  Widget _buildGroupCard(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
      ),
      child: Column(children: children),
    );
  }

  // --- Widget rút gọn cho hàng điều hướng ---
  Widget _buildNavigationTile(IconData icon, String title, {required VoidCallback onTap}) {
    return ListTile(
      leading: Icon(icon, color: Colors.teal[700], size: 22),
      title: Text(title, style: const TextStyle(fontSize: 15, color: Colors.black87)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
      onTap: onTap,
    );
  }
}

// =========================================================================
// CÁC TRANG PLACEHOLDER (Giao diện mẫu/chờ để tránh lỗi compile)
// Sau này bạn hãy viết code riêng hoặc import file thật của bạn vào nhé!
// =========================================================================

class RecurringTransactionsScreen extends StatelessWidget {
  const RecurringTransactionsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thu nhập & Chi phí định kỳ')),
      body: const Center(child: Text('Trang tùy ý chỉnh sửa nhanh định kỳ (Chờ viết thêm)')),
    );
  }
}

class CategoryEditPlaceholderScreen extends StatelessWidget {
  const CategoryEditPlaceholderScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chỉnh sửa danh mục')),
      body: const Center(child: Text('Trang chỉnh sửa danh mục đã có sẵn của bạn')),
    );
  }
}

class InitialBalanceScreen extends StatelessWidget {
  const InitialBalanceScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Số dư ban đầu')),
      body: const Center(child: Text('Trang nhập nhanh số dư tài khoản ban đầu')),
    );
  }
}

class SecurityLockScreen extends StatelessWidget {
  const SecurityLockScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thiết lập mật mã')),
      body: const Center(child: Text('Trang nhập mã PIN / Mật khẩu bảo mật app')),
    );
  }
}