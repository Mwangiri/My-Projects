class SavingsGoal {
  final int? goalId;
  final int userId;
  final String title;
  final double targetAmount;
  final double savedAmount;
  final DateTime deadline;

  SavingsGoal({
    this.goalId,
    required this.userId,
    required this.title,
    required this.targetAmount,
    required this.savedAmount,
    required this.deadline,
  });

  Map<String, dynamic> toMap() {
    return {
      'goalId': goalId,
      'userId': userId,
      'title': title,
      'targetAmount': targetAmount,
      'savedAmount': savedAmount,
      'deadline': deadline.toIso8601String(),
    };
  }

  factory SavingsGoal.fromMap(Map<String, dynamic> map) {
    return SavingsGoal(
      goalId: map['goalId'],
      userId: map['userId'],
      title: map['title'] ?? 'Goal',
      targetAmount: map['targetAmount'],
      savedAmount: map['savedAmount'],
      deadline: DateTime.parse(map['deadline']),
    );
  }
}
