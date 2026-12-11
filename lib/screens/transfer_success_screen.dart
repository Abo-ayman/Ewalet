import 'package:flutter/material.dart';
import '../models/transfer_model.dart';
import '../state/wallet_store.dart';
import '../widgets/common_widgets.dart';
import 'transaction_receipt_screen.dart';

class TransferSuccessScreen extends StatelessWidget {
  const TransferSuccessScreen({super.key, required this.transfer});
  final Transfer transfer;
  static const Color bgColor = Color(0xFF1A1E29);
  static const Color cardColor = Color(0xFF232937);
  static const Color cardBorderColor = Color(0xFF2D3446);
  static const Color primaryButtonColor = Color(0xFF6B8DD6);
  static const Color successCircleOuter = Color(0xFF263B42);
  static const Color successCircleBorder = Color(0xFF334C54);
  static const Color successCheckColor = Color(0xFF388E83);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textLabel = Color(0xFFB5BAC9);
  bool get _out => transfer.isOutgoing;
  String get _recipientName => transfer.name;
  String get _amountText => '${transfer.currency.code} ${Fmt.amount(transfer.amount)}';
  String get _successAmountText => transfer.currency.code == 'USD'
      ? '\$ ${Fmt.amount(transfer.amount)}'
      : _amountText;
  String get _note => transfer.note ?? '—';
  String _last4(String s) => s.length <= 4 ? s : s.substring(s.length - 4);

  void _shareReceipt(BuildContext context) {
    final me = WalletScope.read(context).currentUser;
    final sender = _out ? me : transfer.account;
    final recipient = _out ? transfer.account : me;
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TransactionReceiptScreen(
      operationType: _out ? 'حوالة صادرة' : 'حوالة واردة',
      transactionId: transfer.id,
      transactionDateTime: Fmt.dateTime(transfer.date),
      senderName: transfer.anonymous && _out ? 'مرسل مجهول' : sender.name,
      senderAccountLast4: _last4(sender.accountNumber),
      recipientName: recipient.name,
      recipientAccountLast4: _last4(recipient.accountNumber),
      amountText: _amountText,
      note: transfer.note?.trim().isNotEmpty == true ? transfer.note!.trim() : '-',
      createdDate: Fmt.dateTime(transfer.date),
      autoShare: true,
    )));
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Align(alignment: Alignment.centerRight, child: IconButton(
            padding: EdgeInsets.zero, constraints: const BoxConstraints(),
            icon: const Icon(Icons.arrow_back_ios, color: textPrimary, size: 22),
            onPressed: () => Navigator.maybePop(context))),
          const SizedBox(height: 24),
          Expanded(child: SingleChildScrollView(child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: Container(width: 112, height: 112,
                decoration: BoxDecoration(color: successCircleOuter, shape: BoxShape.circle,
                  border: Border.all(color: successCircleBorder, width: 2)),
                child: const Icon(Icons.check_rounded, color: successCheckColor, size: 62))),
              const SizedBox(height: 22),
              const Text('نجحت!', textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'Tajawal', color: textPrimary, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text(_out ? 'تم إرسال الحوالة بنجاح!' : 'تم استلام الحوالة بنجاح!',
                textAlign: TextAlign.center,
                style: const TextStyle(fontFamily: 'Tajawal', color: textPrimary, fontSize: 19, fontWeight: FontWeight.w600)),
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
                decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cardBorderColor)),
                child: Column(children: [
                  _DetailRow(label: _out ? 'اسم المستلم:' : 'اسم المرسل:', value: _recipientName),
                  const SizedBox(height: 24),
                  _DetailRow(label: 'المبلغ:', value: _successAmountText, isLtrValue: true),
                  const SizedBox(height: 24),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('الملاحظة:', style: TextStyle(fontFamily: 'Tajawal', color: textLabel,
                      fontSize: 15, fontWeight: FontWeight.w500)),
                    const SizedBox(width: 12),
                    Expanded(child: Text(_note, textAlign: TextAlign.center,
                      style: const TextStyle(fontFamily: 'Tajawal', color: textPrimary,
                        fontSize: 15, height: 1.5, fontWeight: FontWeight.w500))),
                  ]),
                ]),
              ),
            ],
          ))),
          const SizedBox(height: 12),
          SizedBox(height: 52, child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: primaryButtonColor, foregroundColor: textPrimary,
              elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () => _shareReceipt(context),
            child: const Text('مشاركة الايصال', style: TextStyle(fontFamily: 'Tajawal', fontSize: 16, fontWeight: FontWeight.bold)),
          )),
          const SizedBox(height: 8),
        ]),
      )),
    ),
  );
}

class _DetailRow extends StatelessWidget {
  final String label, value;
  final bool isLtrValue;
  const _DetailRow({required this.label, required this.value, this.isLtrValue = false});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: const TextStyle(fontFamily: 'Tajawal',
        color: TransferSuccessScreen.textLabel, fontSize: 15, fontWeight: FontWeight.w500)),
      const SizedBox(width: 12),
      Expanded(child: Align(
        alignment: Alignment.centerLeft,
        child: Directionality(
          textDirection: isLtrValue ? TextDirection.ltr : TextDirection.rtl,
          child: Text(value, textAlign: TextAlign.left, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontFamily: 'Tajawal',
              color: TransferSuccessScreen.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
        ),
      )),
    ],
  );
}
