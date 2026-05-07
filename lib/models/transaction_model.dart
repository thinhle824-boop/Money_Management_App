class TransactionModel {
  int? id;
  String title;
  double amount;
  DateTime date;
  String categoryName; // Tạm lưu tên danh mục cho đơn giản
  bool isExpense;

  TransactionModel({
    this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.categoryName,
    required this.isExpense,
  });

  // Chuyển Object thành Map để lưu vào SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'date': date.toIso8601String(), // Cấu trúc ngày tháng chuẩn
      'categoryName': categoryName,
      'isExpense': isExpense ? 1 : 0, // SQLite không có bool, dùng 1 (true) và 0 (false)
    };
  }

  // Đọc dữ liệu từ SQLite chuyển lại thành Object
  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'],
      title: map['title'],
      amount: map['amount'],
      date: DateTime.parse(map['date']),
      categoryName: map['categoryName'],
      isExpense: map['isExpense'] == 1,
    );
  }
}