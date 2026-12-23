import 'package:flutter/foundation.dart';

import '../core/constants/game_constants.dart';
import '../models/coin_model.dart';
import 'storage_service.dart';

/// Coin balance and transaction history. Balance can never go negative.
class CoinService extends ChangeNotifier {
  static const _kBalance = 'coins.balance';
  static const _kHistory = 'coins.history';
  static const _kInit = 'coins.initialised';

  final StorageService _store;
  int _balance = 0;
  List<CoinTransaction> _history = [];

  CoinService(this._store) {
    _load();
  }

  int get balance => _balance;
  List<CoinTransaction> get history => List.unmodifiable(_history);
  int get totalEarned =>
      _history.where((t) => t.isCredit).fold(0, (a, t) => a + t.amount);
  int get totalSpent =>
      _history.where((t) => !t.isCredit).fold(0, (a, t) => a - t.amount);

  void _load() {
    if (!_store.getBool(_kInit)) {
      _balance = 0;
      _history = [];
      _store.setBool(_kInit, true);
      earn(GameConstants.startingCoins, 'Welcome bonus');
      return;
    }
    _balance = _store.getInt(_kBalance);
    final raw = _store.getJson(_kHistory);
    if (raw is List) {
      _history = [
        for (final e in raw) CoinTransaction.fromJson(Map<String, dynamic>.from(e))
      ];
    }
  }

  bool canAfford(int amount) => _balance >= amount;

  void earn(int amount, String reason) {
    if (amount <= 0) return;
    _balance += amount;
    _record(amount, reason);
  }

  /// Returns false (and changes nothing) when the balance is too low.
  bool spend(int amount, String reason) {
    if (amount <= 0) return true;
    if (_balance < amount) return false;
    _balance -= amount;
    _record(-amount, reason);
    return true;
  }

  void _record(int amount, String reason) {
    _history.insert(0, CoinTransaction(amount, reason, DateTime.now()));
    if (_history.length > GameConstants.maxCoinHistory) {
      _history = _history.sublist(0, GameConstants.maxCoinHistory);
    }
    _store.setInt(_kBalance, _balance);
    _store.setJson(_kHistory, [for (final t in _history) t.toJson()]);
    notifyListeners();
  }

  void reload() {
    _history = [];
    _load();
    notifyListeners();
  }
}
