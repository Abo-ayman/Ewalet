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
    heightFactor: 0.6,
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
    final a = widget.account;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // نافذة التحويل مباشرة، دون نافذة استعراض حساب منفصلة
          const Text(
            'تحويل أموال',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),

          // الصورة الرمزية
          Center(
            child: Container(
              width: 100,
              height: 100,
              decoration: const BoxDecoration(
                color: AppColors.avatarBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person_rounded,
                  color: AppColors.primary, size: 64),
            ),
          ),
          const SizedBox(height: 18),

          // الاسم + علامة التوثيق
          Center(
            child: VerifiedName(
              name: a.name,
              verified: a.verified,
              iconSize: 26,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 10),

          // رقم الحساب المخفي
          Center(
            child: Text(
              a.maskedNumber,
              textDirection: TextDirection.ltr,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // العملة
          CurrencySelector(
            value: _currency,
            onChanged: (c) => setState(() {
              _currency = c;
              _amountError = null;
            }),
          ),
          const SizedBox(height: 10),
          Text(
            'الرصيد المتاح: ${Fmt.amount(store.balanceOf(_currency))} ${_currency.symbol}',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
          const SizedBox(height: 20),

          // المبلغ
          AppTextField(
            label: 'المبلغ المحول',
            hint: 'أدخل المبلغ',
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            errorText: _amountError,
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              if (_amountError != null) setState(() => _amountError = null);
            },
          ),
          const SizedBox(height: 24),

          // الملاحظة
          AppTextField(
            label: 'ملاحظة',
            hint: 'اكتب ملاحظة',
            controller: _note,
            keyboardType: TextInputType.multiline,
            minLines: 4,
            maxLines: 4,
          ),
          const SizedBox(height: 10),

          // إخفاء الهوية
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _anonymous = !_anonymous),
            child: Row(
              children: [
                Checkbox(
                  value: _anonymous,
                  onChanged: (v) => setState(() => _anonymous = v ?? false),
                  activeColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.textMuted, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const Text(
                  'إخفاء الهوية',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 16),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          PrimaryButton(label: 'إرسال', onPressed: _submit),
        ],
      ),
    );
  }
}
