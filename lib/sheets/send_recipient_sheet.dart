import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/transfer_model.dart';
import '../state/wallet_store.dart';
import '../widgets/common_widgets.dart';

/// نافذة "اسم المستقبل" — أول خطوة بعد الضغط على "إرسال".
/// تُرجع حساباً وهمياً (اسم + رقم حساب + توثيق)، أو null عند الإغلاق.
Future<Account?> showSendRecipientSheet(BuildContext context) {
  return showAppSheet<Account>(context, (_) => const SendRecipientSheet());
}

class SendRecipientSheet extends StatefulWidget {
  const SendRecipientSheet({super.key});

  @override
  State<SendRecipientSheet> createState() => _SendRecipientSheetState();
}

class _SendRecipientSheetState extends State<SendRecipientSheet> {
  final _name = TextEditingController();
  bool _verified = false;

  bool get _hasName => _name.text.trim().isNotEmpty;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _next() {
    if (!_hasName) return;
    final account = WalletScope.read(context).createAccount(
      _name.text,
      verified: _verified,
    );
    Navigator.of(context).pop(account);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHandle(),
          const Text(
            'اسم المستقبل',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
          ),
          const SizedBox(height: 4),

          // حقل الاسم الكبير في المنتصف
          TextField(
            controller: _name,
            autofocus: true,
            textAlign: TextAlign.center,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _next(),
            cursorColor: AppColors.primaryLight,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              hintText: 'أدخل الاسم',
              hintStyle: TextStyle(
                color: AppColors.textMuted.withOpacity(0.6),
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
              border: InputBorder.none,
            ),
          ),
          const SizedBox(height: 20),

          // بطاقة "إضافة علامة التوثيق"
          Material(
            color: AppColors.input,
            borderRadius: BorderRadius.circular(26),
            child: InkWell(
              borderRadius: BorderRadius.circular(26),
              onTap: () => setState(() => _verified = !_verified),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: Row(
                  children: [
                    Icon(
                      Icons.verified,
                      size: 30,
                      color:
                          _verified ? AppColors.verified : AppColors.textMuted,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'إضافة علامة التوثيق',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Switch(
                      value: _verified,
                      onChanged: (v) => setState(() => _verified = v),
                      activeTrackColor: AppColors.verified,
                      inactiveTrackColor: AppColors.circleButton,
                      inactiveThumbColor: AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          PrimaryButton(label: 'التالي', onPressed: _hasName ? _next : null),
        ],
      ),
    );
  }
}
