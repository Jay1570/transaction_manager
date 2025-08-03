class TransactionModel {
  final int? id;
  final String title;
  final double amount;
  final String type;
  final String mode;
  final double balanceAfter;
  final DateTime timestamp;

  TransactionModel({
    this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.mode,
    required this.balanceAfter,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'amount': amount,
    'type': type,
    'mode': mode,
    'balanceAfter': balanceAfter,
    'timestamp': timestamp.toIso8601String(),
  };

  factory TransactionModel.fromMap(Map<String, dynamic> map) =>
      TransactionModel(
        id: map['id'],
        title: map['title'],
        amount: (map['amount'] as num).toDouble(),
        type: map['type'],
        mode: map['mode'],
        balanceAfter: (map['balanceAfter'] as num).toDouble(),
        timestamp: DateTime.parse(map['timestamp']),
      );
}
