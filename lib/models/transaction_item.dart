class TransactionItem {
  final int? transactionId;
  final int userId;
  final String title;
  final double amount;
  final String category;
  final String transactionType; // "Income" or "Expense"
  final DateTime date;

  TransactionItem({
    this.transactionId,
    required this.userId,
    required this.title,
    required this.amount,
    required this.category,
    required this.transactionType,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'transactionId': transactionId,
      'userId': userId,
      'title': title,
      'amount': amount,
      'category': category,
      'transactionType': transactionType,
      'date': date.toIso8601String(),
    };
  }

  factory TransactionItem.fromMap(Map<String, dynamic> map) {
    return TransactionItem(
      transactionId: map['transactionId'],
      userId: map['userId'],
      title: map['title'],
      amount: map['amount'],
      category: map['category'],
      transactionType: map['transactionType'],
      date: DateTime.parse(map['date']),
    );
  }
}
