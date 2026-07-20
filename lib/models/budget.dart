class Budget {
  final int? budgetId;
  final int userId;
  final double monthlyLimit;
  final String month; // Format: 'YYYY-MM'

  Budget({
    this.budgetId,
    required this.userId,
    required this.monthlyLimit,
    required this.month,
  });

  Map<String, dynamic> toMap() {
    return {
      'budgetId': budgetId,
      'userId': userId,
      'monthlyLimit': monthlyLimit,
      'month': month,
    };
  }

  factory Budget.fromMap(Map<String, dynamic> map) {
    return Budget(
      budgetId: map['budgetId'],
      userId: map['userId'],
      monthlyLimit: map['monthlyLimit'],
      month: map['month'],
    );
  }
}
