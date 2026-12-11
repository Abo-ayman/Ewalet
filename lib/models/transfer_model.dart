/// العملات المدعومة.
enum Currency {
  syp(code: 'SYP', symbol: 'ل.س', label: 'ليرة', fullName: 'ليرة سورية'),
  usd(code: 'USD', symbol: r'$', label: 'دولار', fullName: 'دولار أمريكي');

  const Currency({
    required this.code,
    required this.symbol,
    required this.label,
    required this.fullName,
  });

  final String code; // USD — يظهر في الرئيسية
  final String symbol; // $ — يظهر في سجل التحويلات
  final String label; // دولار — زر التبديل في الرئيسية
  final String fullName; // دولار أمريكي — نافذة التحويل والتأكيد
}

/// حساب شخص (مستلم أو مرسل).
class Account {
  const Account({
    required this.name,
    required this.accountNumber,
    this.verified = false,
  });

  final String name;

  /// رقم الحساب (16 رقماً).
  final String accountNumber;

  /// هل يملك علامة التوثيق الزرقاء.
  final bool verified;

  /// **** **** **** 7583
  String get maskedNumber =>
      '**** **** **** ${accountNumber.substring(accountNumber.length - 4)}';

  /// 4512 8733 9012 6524
  String get formattedNumber {
    final b = StringBuffer();
    for (var i = 0; i < accountNumber.length; i++) {
      if (i > 0 && i % 4 == 0) b.write(' ');
      b.write(accountNumber[i]);
    }
    return b.toString();
  }
}

/// نموذج الحوالة.
class Transfer {
  const Transfer({
    required this.id,
    required this.account,
    required this.amount,
    required this.currency,
    required this.isOutgoing,
    required this.date,
    this.note,
    this.anonymous = false,
  });

  final String id;

  /// الطرف الآخر: المستلم إذا كانت مرسلة، والمرسل إذا كانت مستلمة.
  final Account account;
  final double amount;
  final Currency currency;

  /// true = مُرسَلة (أحمر)، false = مُستلَمة (أخضر)
  final bool isOutgoing;
  final DateTime date;
  final String? note;

  /// خيار "إخفاء الهوية" عند الإرسال.
  final bool anonymous;

  String get name => account.name;
}

/// أدوات تنسيق وتحويل بدون حزم خارجية.
class Fmt {
  Fmt._();

  /// 1000 → 1,000   |   6.5 → 6.5   |   27.55 → 27.55
  static String amount(double value) {
    var s = value.toStringAsFixed(2);
    s = s.replaceFirst(RegExp(r'\.?0+$'), ''); // حذف الأصفار الزائدة
    final parts = s.split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return parts.length > 1 ? '$intPart.${parts[1]}' : intPart;
  }

  /// 2026/11/24 - 11:06:25
  static String dateTime(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}/${two(d.month)}/${two(d.day)} - '
        '${two(d.hour)}:${two(d.minute)}:${two(d.second)}';
  }

  /// يحوّل نص المبلغ إلى رقم، ويقبل الأرقام العربية (٥٠٠) والفاصلة العشرية (٫).
  /// يُرجع null إذا كان النص غير صالح.
  static double? parseAmount(String input) {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    final b = StringBuffer();
    for (final ch in input.trim().split('')) {
      final i = arabic.indexOf(ch);
      final j = persian.indexOf(ch);
      if (i >= 0) {
        b.write(i);
      } else if (j >= 0) {
        b.write(j);
      } else if (ch == '٫') {
        b.write('.');
      } else if (ch != ',' && ch != '٬') {
        b.write(ch);
      }
    }
    final value = double.tryParse(b.toString());
    if (value == null || !value.isFinite) return null;
    return value;
  }
}
