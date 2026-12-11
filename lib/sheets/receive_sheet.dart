import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/transfer_model.dart';
import '../state/wallet_store.dart';
import '../widgets/common_widgets.dart';

/// نافذة "استلام" التجريبية: اسم المرسل + العملة + المبلغ.
/// عند الضغط على "استلام" تُضاف الحوالة للرصيد وتظهر باللون الأخضر.
Future<Transfer?> showReceiveSheet(
  BuildContext context, {
  Currency initialCurrency = Currency.syp,
}) {
  return showAppSheet<Transfer>(
    context,
    (_) => ReceiveSheet(initialCurrency: initialCurrency),
  );
}

class ReceiveSheet extends StatefulWidget {
  const ReceiveSheet({super.key, this.initialCurrency = Currency.syp});

  final Currency initialCurrency;

  @override
  State<ReceiveSheet> createState() => _ReceiveSheetState();
}

class _ReceiveSheetState extends State<ReceiveSheet> {
  late Currency _currency = widget.initialCurrency;
  final _name = TextEditingController();
  final _amount = TextEditingController();
  String? _nameError;
  String? _amountError;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    final amount = Fmt.parseAmount(_amount.text);

    final nameError = name.isEmpty ? 'أدخل اسم المرسل' : null;
    final amountError =
        (amount == null || amount <= 0) ? 'أدخل مبلغاً صحيحاً' : null;

    if (nameError != null || amountError != null) {
      setState(() {
        _nameError = nameError;
        _amountError = amountError;
      });
      return;
    }

    final transfer = WalletScope.read(context).receive(
      fromName: name,
      amount: amount!,
      currency: _currency,
    );
    Navigator.of(context).pop(transfer);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          const Text(
            'استلام حوالة',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 26,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'وضع تجريبي: سيُضاف المبلغ إلى رصيدك مباشرة',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 15),
          ),
          const SizedBox(height: 24),
          AppTextField(
            label: 'اسم المرسل',
            hint: 'أدخل الاسم',
            controller: _name,
            autofocus: true,
            errorText: _nameError,
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              if (_nameError != null) setState(() => _nameError = null);
            },
          ),
          const SizedBox(height: 22),
          CurrencySelector(
            value: _currency,
            onChanged: (c) => setState(() => _currency = c),
          ),
          const SizedBox(height: 22),
          AppTextField(
            label: 'المبلغ',
            hint: 'أدخل المبلغ',
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            errorText: _amountError,
            onChanged: (_) {
              if (_amountError != null) setState(() => _amountError = null);
            },
          ),
          const SizedBox(height: 28),
          PrimaryButton(
            label: 'استلام',
            color: AppColors.incoming,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
