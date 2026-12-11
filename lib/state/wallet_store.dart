import 'dart:math';

import 'package:flutter/widgets.dart';

import '../models/transfer_model.dart';

/// مخزن بيانات المحفظة — المصدر الوحيد للأرصدة والحوالات.
///
/// كل الشاشات تقرأ منه، وعند أي تغيير (إرسال / استلام) يستدعي
/// notifyListeners() فتتحدث الرئيسية وشاشة الحوالات وحسابي تلقائياً.
///
/// حالياً البيانات في الذاكرة فقط (وضع تجريبي)، ولاحقاً تستبدل
/// محتوى الدوال باستدعاءات الـ API بدون تغيير الواجهات.
class WalletStore extends ChangeNotifier {
  WalletStore({
    required Map<Currency, double> initialBalances,
    List<Transfer> initialTransfers = const [],
  })  : _initialBalances = Map.of(initialBalances),
        _initialTransfers = List.of(initialTransfers),
        _balances = Map.of(initialBalances),
        _transfers = List.of(initialTransfers);

  final Map<Currency, double> _initialBalances;
  final List<Transfer> _initialTransfers;
  final Map<Currency, double> _balances;
  final List<Transfer> _transfers;
  final Random _random = Random();
  String _myName = me.name;

  /// حساب المستخدم نفسه (بيانات وهمية).
  static const Account me = Account(
    name: 'المستخدم التجريبي',
    accountNumber: '4512873390126524',
    verified: true,
  );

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
  }

  // ---------------- القراءة ----------------

  double balanceOf(Currency c) => _balances[c] ?? 0;

  /// الرصيد المعلّق — صفر دائماً في الوضع التجريبي.
  double pendingOf(Currency c) => 0;

  /// كل الحوالات، الأحدث أولاً.
  List<Transfer> get transfers => List.unmodifiable(_transfers);

  // ---------------- العمليات ----------------

  /// ينشئ حساباً جديداً برقم حساب وهمي.
  Account createAccount(String name, {bool verified = false}) {
    return Account(
      name: name.trim(),
      accountNumber: _randomDigits(16),
      verified: verified,
    );
  }

  /// إرسال حوالة: يخصم من الرصيد ويضيفها لأعلى القائمة.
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
    return transfer;
  }

  /// استلام حوالة (محاكاة): يضيف للرصيد ويضيفها لأعلى القائمة باللون الأخضر.
  Transfer receive({
    required String fromName,
    required double amount,
    required Currency currency,
  }) {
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
    return transfer;
  }

  /// يرجع كل شيء للبيانات التجريبية الأولى.
  void reset() {
    _myName = me.name;
    _balances
      ..clear()
      ..addAll(_initialBalances);
    _transfers
      ..clear()
      ..addAll(_initialTransfers);
    notifyListeners();
  }

  // ---------------- أدوات داخلية ----------------

  /// يقرّب لخانتين عشريتين حتى لا تظهر أخطاء مثل 26.049999.
  double _round(double v) => (v * 100).roundToDouble() / 100;

  /// أرقام عشوائية، أول رقم لا يكون صفراً.
  String _randomDigits(int length) {
    final b = StringBuffer()..write(_random.nextInt(9) + 1);
    for (var i = 1; i < length; i++) {
      b.write(_random.nextInt(10));
    }
    return b.toString();
  }
}

/// يوصل WalletStore لكل الشاشات.
///
/// - `WalletScope.of(context)`   داخل build: الشاشة تُعاد رسمها عند التغيير.
/// - `WalletScope.read(context)` داخل دوال الأزرار: قراءة فقط بدون اشتراك.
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
