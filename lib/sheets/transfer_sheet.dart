import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../dialogs/confirm_transaction_dialog.dart';
import '../models/transfer_model.dart';
import '../state/wallet_store.dart';
import '../widgets/common_widgets.dart';

/// نافذة "تحويل أموال" (استعراض الحساب): المبلغ + العملة + الملاحظة.
///
/// عند الضغط على "إرسال" تظهر نافذة التأكيد، وبعد التأكيد تُنفَّذ الحوالة
/// وتُرجَع النافذة الحوالةَ الجديدة. تُرجع null إذا أُغلقت بدون إرسال.
Future<Transfer?> showTransferSheet(
  BuildContext context,
  Account account, {
  Currency initialCurrency = Currency.syp,
}) {
  return showAppSheet<Transfer>(
    context,
    (_) => TransferSheet(account: account, initialCurrency: initialCurrency),
    heightFactor: 0.88,
  );
}

class TransferSheet extends StatefulWidget {
  const TransferSheet({
    super.key,
    required this.account,
    this.initialCurrency = Currency.syp,
  });

  final Account account;
  final Currency initialCurrency;

  @override
  State<TransferSheet> createState() => _TransferSheetState();
}

class _TransferSheetState extends State<TransferSheet> {
  late Currency _currency = widget.initialCurrency;
  final _amount = TextEditingController();
  final _note = TextEditingController();
  bool _anonymous = false;
  bool _busy = false;
  String? _amountError;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final store = WalletScope.read(context);

    // 1) التحقق من المبلغ
    final amount = Fmt.parseAmount(_amount.text);
    if (amount == null || amount <= 0) {
      setState(() => _amountError = 'أدخل مبلغاً صحيحاً');
      return;
    }
    final available = store.balanceOf(_currency);
    if (amount > available) {
      setState(() => _amountError =
          'الرصيد غير كافٍ — المتاح ${Fmt.amount(available)} ${_currency.symbol}');
      return;
    }
    setState(() => _amountError = null);
    FocusScope.of(context).unfocus();

    // 2) نافذة التأكيد
    _busy = true;
    final confirmed = await ConfirmTransactionDialog.show(
      context,
      amount: Fmt.amount(amount),
      currency: _currency.fullName,
      accountName: widget.account.name,
    );
    _busy = false;
    if (confirmed != true || !mounted) return;

    // 3) تنفيذ الحوالة وإرجاعها
    final note = _note.text.trim();
    final transfer = store.send(
      to: widget.account,
      amount: amount,
      currency: _currency,
      note: note.isEmpty ? null : note,
      anonymous: _anonymous,
    );
    Navigator.of(context).pop(transfer);
  }


  @override
  Widget build(BuildContext context) {
    final store = WalletScope.of(context);
    final account = widget.account;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
        decoration: const BoxDecoration(
          color: Color(0xFF1E2230),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('تحويل أموال', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(color: const Color(0xFF333747), borderRadius: BorderRadius.circular(12)),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.info_outline, color: Colors.white, size: 22),
                    onPressed: () => showAppSnack(context, 'راجع اسم المستلم ورقم حسابه قبل إرسال الحوالة'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Center(
              child: Container(
                width: 72, height: 72,
                decoration: const BoxDecoration(color: Color(0xFF2B3245), shape: BoxShape.circle),
                child: const Icon(Icons.person, color: Color(0xFF6C8CD5), size: 40),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: VerifiedName(
                name: account.name,
                verified: account.verified,
                iconSize: 20,
                style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 6),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                '**** **** **** ${account.accountNumber.substring(account.accountNumber.length - 4)}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFD0D4E0), fontSize: 14, letterSpacing: 1.5, fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: _TransferCurrencyButton(
                  label: 'ليرة سورية',
                  selected: _currency == Currency.syp,
                  onTap: () => setState(() { _currency = Currency.syp; _amountError = null; }),
                )),
                const SizedBox(width: 12),
                Expanded(child: _TransferCurrencyButton(
                  label: 'دولار أمريكي',
                  selected: _currency == Currency.usd,
                  onTap: () => setState(() { _currency = Currency.usd; _amountError = null; }),
                )),
              ],
            ),
            const SizedBox(height: 14),
            const Text('المبلغ المحول', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 7),
            SizedBox(
              height: _amountError == null ? 48 : 68,
              child: TextField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) { if (_amountError != null) setState(() => _amountError = null); },
                style: const TextStyle(color: Colors.white, fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'أدخل المبلغ',
                  hintStyle: const TextStyle(color: Color(0xFF8E93A6), fontSize: 14),
                  errorText: _amountError,
                  filled: true,
                  fillColor: const Color(0xFF333747),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF6C8CD5), width: 1.3)),
                ),
              ),
            ),
            if (_amountError == null) ...[
              const SizedBox(height: 5),
              Text(
                'الرصيد المتاح: ${Fmt.amount(store.balanceOf(_currency))} ${_currency.symbol}',
                style: const TextStyle(color: Color(0xFF8E93A6), fontSize: 12),
              ),
            ],
            const SizedBox(height: 10),
            const Text('ملاحظة', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 7),
            SizedBox(
              height: 96,
              child: TextField(
                controller: _note,
                maxLines: 3,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'اكتب ملاحظة',
                  hintStyle: const TextStyle(color: Color(0xFF8E93A6), fontSize: 14),
                  filled: true,
                  fillColor: const Color(0xFF333747),
                  contentPadding: const EdgeInsets.all(13),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF6C8CD5), width: 1.3)),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C8CD5),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _submit,
                child: const Text('إرسال', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TransferCurrencyButton extends StatelessWidget {
  const _TransferCurrencyButton({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF6C8CD5) : const Color(0xFF333747),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(color: selected ? Colors.white : const Color(0xFFB5BAC9), fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

