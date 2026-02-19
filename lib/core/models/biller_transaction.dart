class BillerTransaction {
  final String id;
  final String type;
  final double amount;
  final String status;
  final DateTime timestamp;
  final Map<String, dynamic> details;

  BillerTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.status,
    required this.timestamp,
    this.details = const {},
  });

  factory BillerTransaction.fromJson(Map<String, dynamic> json) {
    return BillerTransaction(
      id: json['id'] as String,
      type: json['type'] as String,
      amount: (json['amount'] as num).toDouble(),
      status: json['status'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      details: json['details'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'amount': amount,
      'status': status,
      'timestamp': timestamp.toIso8601String(),
      'details': details,
    };
  }

  BillerTransaction copyWith({
    String? id,
    String? type,
    double? amount,
    String? status,
    DateTime? timestamp,
    Map<String, dynamic>? details,
  }) {
    return BillerTransaction(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
      details: details ?? this.details,
    );
  }
}
