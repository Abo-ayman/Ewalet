import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/transfer_model.dart';

/// مخزن المحفظة مع حفظ محلي دائم للأرصدة والحوالات واسم المستخدم.
class WalletStore extends ChangeNotifier {
  WalletStore({
    required Map<Currency, double> initialBalances,
    List<Transfer> initialTransfers = const [],
    String initialName = 'المستخدم التجريبي',
    bool initialRestrictedMode = false,
    SharedPreferences? preferences,
  })  : _initialBalances = Map.of(initialBalances),
        _initialTransfers = List.of(initialTransfers),
        _balances = Map.of(initialBalances),
        _transfers = List.of(initialTransfers),
        _myName = initialName,
        _restrictedMode = initialRestrictedMode,
        _preferences = preferences;

  final Map<Currency, double> _initialBalances;
  final List<Transfer> _initialTransfers;
  final Map<Currency, double> _balances;
  final List<Transfer> _transfers;
  final Random _random = Random();
  final SharedPreferences? _preferences;
  String _myName;
  bool _restrictedMode;
  bool _restrictedAttempted = false;

  static const String _storageKey = 'sham_cash_wallet_data_v1';

  /// تحميل البيانات المحفوظة قبل عرض واجهة التطبيق.
  /// إذا لم توجد بيانات سابقة، يبدأ بالبيانات التجريبية الأولية.
  static Future<WalletStore> load({
    required Map<Currency, double> initialBalances,
    List<Transfer> initialTransfers = const [],
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return WalletStore(
        initialBalances: initialBalances,
        initialTransfers: initialTransfers,
        preferences: prefs,
      );
    }

    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final savedBalances = <Currency, double>{};
      final balanceData = data['balances'] as Map<String, dynamic>? ?? {};
      for (final currency in Currency.values) {
        final value = balanceData[currency.code];
        savedBalances[currency] =
            value is num ? value.toDouble() : (initialBalances[currency] ?? 0);
      }

      final savedTransfers = <Transfer>[];
      final transferData = data['transfers'];
      if (transferData is List) {
        for (final item in transferData) {
          if (item is Map<String, dynamic>) {
            savedTransfers.add(_transferFromJson(item));
          } else if (item is Map) {
            savedTransfers.add(_transferFromJson(Map<String, dynamic>.from(item)));
          }
        }
      }

      final store = WalletStore(
        initialBalances: initialBalances,
        initialTransfers: initialTransfers,
        preferences: prefs,
        initialRestrictedMode: data['restrictedMode'] as bool? ?? false,
        initialName: (data['myName'] as String?)?.trim().isNotEmpty == true
            ? (data['myName'] as String).trim()
            : me.name,
      );
      store._balances
        ..clear()
        ..addAll(savedBalances);
      store._transfers
        ..clear()
        ..addAll(savedTransfers);
      return store;
    } catch (_) {
      // ملف تالف أو إصدار قديم: لا نوقف تشغيل التطبيق.
      return WalletStore(
        initialBalances: initialBalances,
        initialTransfers: initialTransfers,
        preferences: prefs,
      );
    }
  }

  static Transfer _transferFromJson(Map<String, dynamic> json) {
    final accountJson = Map<String, dynamic>.from(json['account'] as Map);
    final currency = Currency.values.firstWhere(
      (c) => c.code == json['currency'],
      orElse: () => Currency.syp,
    );
    return Transfer(
      id: json['id'] as String,
      account: Account(
        name: accountJson['name'] as String? ?? '',
        accountNumber: accountJson['accountNumber'] as String? ?? '0000000000000000',
        verified: accountJson['verified'] as bool? ?? false,
      ),
      amount: (json['amount'] as num).toDouble(),
      currency: currency,
      isOutgoing: json['isOutgoing'] as bool? ?? false,
      date: DateTime.parse(json['date'] as String),
      note: json['note'] as String?,
      anonymous: json['anonymous'] as bool? ?? false,
    );
  }

  static Map<String, dynamic> _transferToJson(Transfer transfer) => {
    'id': transfer.id,
    'account': {
      'name': transfer.account.name,
      'accountNumber': transfer.account.accountNumber,
      'verified': transfer.account.verified,
    },
    'amount': transfer.amount,
    'currency': transfer.currency.code,
    'isOutgoing': transfer.isOutgoing,
    'date': transfer.date.toIso8601String(),
    'note': transfer.note,
    'anonymous': transfer.anonymous,
  };

  Future<void> _persist() async {
    final prefs = _preferences;
    if (prefs == null) return;
    final data = <String, dynamic>{
      'version': 1,
      'myName': _myName,
      'restrictedMode': _restrictedMode,
      'balances': {
        for (final currency in Currency.values)
          currency.code: balanceOf(currency),
      },
      'transfers': _transfers.map(_transferToJson).toList(),
    };
    await prefs.setString(_storageKey, jsonEncode(data));
  }

  /// حساب المستخدم نفسه (بيانات افتراضية).
  static const Account me = Account(
    name: 'المستخدم التجريبي',
    accountNumber: '4512873390126524',
    verified: true,
  );

  bool get restrictedMode => _restrictedMode;

  void setRestrictedMode(bool value) {
    if (_restrictedMode == value) return;
    _restrictedMode = value;
    notifyListeners();
    unawaited(_persist());
  }

  void markRestrictedAttempt() => _restrictedAttempted = true;

  bool consumeRestrictedAttempt() {
    final attempted = _restrictedAttempted;
    _restrictedAttempted = false;
    return attempted;
  }

  Account get currentUser => Account(
        name: _myName,
        accountNumber: me.accountNumber,
        verified: me.verified,
      );

  void updateCurrentUserName(String name) {
    final value = name.trim();
    if (value.isEmpty || value == _myName) return;
    _myName = value;
    notifyListeners();
    unawaited(_persist());
  }

  // ---------------- القراءة ----------------

  double balanceOf(Currency c) => _balances[c] ?? 0;
  double pendingOf(Currency c) => 0;
  List<Transfer> get transfers => List.unmodifiable(_transfers);

  // ---------------- العمليات ----------------

  Account createAccount(String name, {bool verified = false}) {
    return Account(
      name: name.trim(),
      accountNumber: _randomDigits(16),
      verified: verified,
    );
  }

  Transfer send({
    required Account to,
    required double amount,
    required Currency currency,
    String? note,
    bool anonymous = false,
  }) {
    if (amount <= 0 || amount > balanceOf(currency)) {
      throw StateError('الرصيد غير كافٍ');
    }
    final transfer = Transfer(
      id: _randomDigits(9),
      account: to,
      amount: _round(amount),
      currency: currency,
      isOutgoing: true,
      date: DateTime.now(),
      note: note,
      anonymous: anonymous,
    );
    _balances[currency] = _round(balanceOf(currency) - amount);
    _transfers.insert(0, transfer);
    notifyListeners();
    unawaited(_persist());
    return transfer;
  }

  Transfer receive({
    required String fromName,
    required double amount,
    required Currency currency,
  }) {
    if (amount <= 0) throw StateError('المبلغ يجب أن يكون أكبر من صفر');
    final transfer = Transfer(
      id: _randomDigits(9),
      account: createAccount(fromName),
      amount: _round(amount),
      currency: currency,
      isOutgoing: false,
      date: DateTime.now(),
    );
    _balances[currency] = _round(balanceOf(currency) + amount);
    _transfers.insert(0, transfer);
    notifyListeners();
    unawaited(_persist());
    return transfer;
  }

  /// إعادة البيانات التجريبية وحفظها كالحالة الجديدة.
  void reset() {
    _myName = me.name;
    _restrictedMode = false;
    _balances
      ..clear()
      ..addAll(_initialBalances);
    _transfers
      ..clear()
      ..addAll(_initialTransfers);
    notifyListeners();
    unawaited(_persist());
  }

  double _round(double v) => (v * 100).roundToDouble() / 100;

  String _randomDigits(int length) {
    final b = StringBuffer()..write(_random.nextInt(9) + 1);
    for (var i = 1; i < length; i++) {
      b.write(_random.nextInt(10));
    }
    return b.toString();
  }
}

/// يوصل WalletStore لكل الشاشات.
class WalletScope extends InheritedNotifier<WalletStore> {
  const WalletScope({
    super.key,
    required WalletStore store,
    required super.child,
  }) : super(notifier: store);

  static WalletStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<WalletScope>();
    assert(scope != null, 'WalletScope غير موجود فوق هذه الشاشة');
    return scope!.notifier!;
  }

  static WalletStore read(BuildContext context) {
    final element =
        context.getElementForInheritedWidgetOfExactType<WalletScope>();
    assert(element != null, 'WalletScope غير موجود فوق هذه الشاشة');
    return (element!.widget as WalletScope).notifier!;
  }
}
