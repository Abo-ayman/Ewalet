import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_colors.dart';
import '../models/transfer_model.dart';
import '../widgets/common_widgets.dart';

/// شاشة "نجحت!" — تظهر بعد إرسال الحوالة، وتُستخدم أيضاً كإيصال
/// عند الضغط المطوّل على أي حوالة.
class TransferSuccessScreen extends StatelessWidget {
  const TransferSuccessScreen({super.key, required this.transfer});

  final Transfer transfer;

  bool get _out => transfer.isOutgoing;

  String get _receiptText {
    final lines = <String>[
      _out ? 'إيصال حوالة مُرسلة' : 'إيصال حوالة مُستلمة',
      '${_out ? 'اسم المستلم' : 'اسم المرسل'}: ${transfer.name}',
      'المبلغ: ${Fmt.amount(transfer.amount)} ${transfer.currency.code}',
      'رقم العملية: #${transfer.id}',
      'التاريخ: ${Fmt.dateTime(transfer.date)}',
      if (transfer.note != null) 'الملاحظة: ${transfer.note}',
    ];
    return lines.join('\n');
  }

  /// "مشاركة الإيصال" — حالياً ينسخ نص الإيصال.
  /// لاحقاً يمكنك استخدام حزمة share_plus لفتح قائمة المشاركة.
  Future<void> _shareReceipt(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: _receiptText));
    if (!context.mounted) return;
    showAppSnack(context, 'تم نسخ الإيصال، يمكنك لصقه في أي محادثة');
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 12);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded),
                    color: AppColors.textPrimary,
                    iconSize: 26,
                  ),
                ),
                // Keep the success summary within roughly the upper half of the screen.
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.42,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 4),
                        const _SuccessBadge(),
                        const SizedBox(height: 10),
                        const Text(
                          'نجحت!',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _out
                              ? 'تم إرسال الحوالة بنجاح!'
                              : 'تم استلام الحوالة بنجاح!',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // بطاقة التفاصيل
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
                          decoration: BoxDecoration(
                            color: AppColors.receiptCard,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: AppColors.receiptBorder),
                          ),
                          child: Column(
                            children: [
                              _InfoRow(
                                label: _out ? 'اسم المستلم:' : 'اسم المرسل:',
                                value: transfer.name,
                                bold: true,
                                verified: transfer.account.verified,
                              ),
                              gap,
                              _InfoRow(
                                label: 'المبلغ:',
                                value:
                                    '${transfer.currency.symbol} ${Fmt.amount(transfer.amount)}',
                                bold: true,
                                ltr: true,
                              ),
                              gap,
                              _InfoRow(
                                label: 'رقم العملية:',
                                value: '#${transfer.id}',
                                ltr: true,
                              ),
                              gap,
                              _InfoRow(
                                label: 'التاريخ:',
                                value: Fmt.dateTime(transfer.date),
                                ltr: true,
                              ),
                              if (transfer.note != null) ...[
                                gap,
                                _InfoRow(
                                  label: 'الملاحظة:',
                                  value: transfer.note!,
                                ),
                              ],
                              if (transfer.anonymous) ...[
                                gap,
                                const _InfoRow(label: 'الهوية:', value: 'مخفية'),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 12),
                  child: PrimaryButton(
                    label: 'مشاركة الإيصال',
                    onPressed: () => _shareReceipt(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SuccessBadge extends StatelessWidget {
  const _SuccessBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: AppColors.successFill,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.successAccent, width: 2),
      ),
      child: const Icon(
        Icons.check_rounded,
        color: AppColors.successAccent,
        size: 80,
      ),
    );
  }
}

/// سطر (عنوان : قيمة) — القيمة على الطرف الأيسر كما في التصميم.
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.ltr = false,
    this.verified = false,
  });

  final String label;
  final String value;
  final bool bold;
  final bool ltr;
  final bool verified;

  @override
  Widget build(BuildContext context) {
    final valueStyle = TextStyle(
      color: AppColors.textSecondary,
      fontSize: 16,
      height: 1.5,
      fontWeight: bold ? FontWeight.w600 : FontWeight.w500,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            height: 1.5,
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: verified
                ? VerifiedName(name: value, verified: true, style: valueStyle)
                : Text(
                    value,
                    textAlign: TextAlign.left,
                    textDirection: ltr ? TextDirection.ltr : null,
                    style: valueStyle,
                  ),
          ),
        ),
      ],
    );
  }
}
