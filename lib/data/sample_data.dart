import '../models/transfer_model.dart';

/// بيانات تجريبية للعرض فقط — احذفها عند الربط مع الـ API.

const _ahmad = Account(name: 'أحمد التجريبي', accountNumber: '4000123412347583');
const _sara = Account(name: 'سارة التجريبية', accountNumber: '4111222233334444');
const _cafe = Account(
  name: 'مقهى تجريبي',
  accountNumber: '5555666677788824',
  verified: true,
);
const _shop = Account(
  name: 'متجر تجريبي',
  accountNumber: '5123456789016524',
  verified: true,
);

/// الرصيد الابتدائي.
const Map<Currency, double> sampleBalances = {
  Currency.usd: 27.55,
  Currency.syp: 50000.0,
};

/// حوالات ابتدائية (الأحدث أولاً).
List<Transfer> buildSampleTransfers() {
  final now = DateTime.now();
  return [
    Transfer(
      id: '619739428',
      account: _ahmad,
      amount: 1.5,
      currency: Currency.usd,
      isOutgoing: true,
      date: now.subtract(const Duration(minutes: 25)),
    ),
    Transfer(
      id: '619193530',
      account: _cafe,
      amount: 300,
      currency: Currency.syp,
      isOutgoing: true,
      date: now.subtract(const Duration(hours: 2)),
      note: 'حساب القهوة',
    ),
    Transfer(
      id: '618445559',
      account: _sara,
      amount: 2.5,
      currency: Currency.usd,
      isOutgoing: false,
      date: now.subtract(const Duration(hours: 5)),
    ),
    Transfer(
      id: '618253090',
      account: _shop,
      amount: 2000,
      currency: Currency.syp,
      isOutgoing: true,
      date: now.subtract(const Duration(days: 1)),
    ),
    Transfer(
      id: '618231945',
      account: _sara,
      amount: 1050,
      currency: Currency.syp,
      isOutgoing: false,
      date: now.subtract(const Duration(days: 1, hours: 3)),
    ),
    Transfer(
      id: '617773577',
      account: _shop,
      amount: 10,
      currency: Currency.usd,
      isOutgoing: true,
      date: now.subtract(const Duration(days: 2)),
    ),
  ];
}
