class AppAlert {
  final int? alertId;
  final int userId;
  final String message;
  final DateTime date;

  AppAlert({
    this.alertId,
    required this.userId,
    required this.message,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'alertId': alertId,
      'userId': userId,
      'message': message,
      'date': date.toIso8601String(),
    };
  }

  factory AppAlert.fromMap(Map<String, dynamic> map) {
    return AppAlert(
      alertId: map['alertId'],
      userId: map['userId'],
      message: map['message'],
      date: DateTime.parse(map['date']),
    );
  }
}
