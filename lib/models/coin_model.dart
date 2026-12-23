class CoinTransaction {
  final int amount; // positive = earned, negative = spent
  final String reason;
  final DateTime time;

  const CoinTransaction(this.amount, this.reason, this.time);

  bool get isCredit => amount >= 0;

  Map<String, dynamic> toJson() =>
      {'a': amount, 'r': reason, 't': time.millisecondsSinceEpoch};

  factory CoinTransaction.fromJson(Map<String, dynamic> j) => CoinTransaction(
        j['a'] as int,
        j['r'] as String,
        DateTime.fromMillisecondsSinceEpoch(j['t'] as int),
      );
}
