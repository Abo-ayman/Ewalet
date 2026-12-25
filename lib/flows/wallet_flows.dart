import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/transfer_model.dart';
import '../screens/transfer_success_screen.dart';
import '../state/wallet_store.dart';
import '../sheets/receive_sheet.dart';
import '../sheets/send_recipient_sheet.dart';
import '../sheets/transfer_sheet.dart';
import '../widgets/common_widgets.dart';

/// تسلسل الشاشات (السيناريو) في مكان واحد:
///
/// إرسال:  اسم المستقبل ← استعراض الحساب ← تأكيد ← نجاح
/// استلام: نافذة الاستلام ← رسالة نجاح
///
/// مرّر دائماً context الخاص بالشاشة (State.context) وليس context
/// عنصر داخل قائمة، لأن عناصر القوائم قد تُحذف أثناء الانتظار.
class WalletFlows {
  WalletFlows._();

  /// زر "إرسال" في الرئيسية.
  static Future<void> send(
    BuildContext context, {
    Currency currency = Currency.syp,
  }) async {
    final account = await showSendRecipientSheet(context);
    if (account == null || !context.mounted) return;
    await openAccount(context, account, currency: currency);
  }

  /// نافذة استعراض الحساب (تحويل أموال) لحساب معيّن،
  /// ثم شاشة النجاح إذا تمت الحوالة.
  static Future<void> openAccount(
    BuildContext context,
    Account account, {
    Currency currency = Currency.syp,
    VoidCallback? onRestricted,
  }) async {
    final store = WalletScope.read(context);
    final transfer = await showTransferSheet(
      context,
      account,
      initialCurrency: currency,
    );
    if (!context.mounted) return;
    if (store.consumeRestrictedAttempt()) {
      showAppSnack(
        context,
        'الحساب مقيد 24 ساعة الرجاء مراسلة الدعم',
        color: Colors.red,
        duration: const Duration(seconds: 3),
      );
      await Future<void>.delayed(const Duration(seconds: 3));
      if (!context.mounted) return;
      onRestricted?.call();
      return;
    }
    if (transfer == null) return;
    await openReceipt(context, transfer);
  }

  /// شاشة النجاح / الإيصال.
  static Future<void> openReceipt(BuildContext context, Transfer transfer) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TransferSuccessScreen(transfer: transfer),
      ),
    );
  }

  /// زر "استلام" في الرئيسية.
  static Future<void> receive(
    BuildContext context, {
    Currency currency = Currency.syp,
  }) async {
    final t = await showReceiveSheet(context, initialCurrency: currency);
    if (t == null || !context.mounted) return;
    showAppSnack(
      context,
      'تم استلام ${Fmt.amount(t.amount)} ${t.currency.symbol} من ${t.name}',
      color: AppColors.incoming,
    );
  }
}
