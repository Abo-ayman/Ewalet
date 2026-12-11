import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/transfer_model.dart';
import '../widgets/common_widgets.dart';

/// شاشة نجاح الحوالة، وتُستخدم أيضاً لعرض الإيصال عند الضغط المطوّل.
class TransferSuccessScreen extends StatelessWidget {
  const TransferSuccessScreen({super.key, required this.transfer});

  final Transfer transfer;

  final GlobalKey _receiptKey = GlobalKey();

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

  String get _amountText =>
      '${Fmt.amount(transfer.amount)} ${transfer.currency.symbol}';

  String get _note => transfer.note ?? '—';

  String get _receiptText {
    final lines = <String>[
      _out ? 'إيصال حوالة مُرسلة' : 'إيصال حوالة مُستلمة',
      '${_out ? 'اسم المستلم' : 'اسم المرسل'}: $_recipientName',
      'المبلغ: $_amountText',
      'رقم العملية: #${transfer.id}',
      'التاريخ: ${Fmt.dateTime(transfer.date)}',
      if (transfer.note != null) 'الملاحظة: ${transfer.note}',
    ];
    return lines.join('\n');
  }

  Future<void> _shareReceipt(BuildContext context) async {
    try {
      final renderObject =
          _receiptKey.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        showAppSnack(context, 'تعذّر تجهيز صورة الإيصال');
        return;
      }

      final image = await renderObject.toImage(pixelRatio: 3);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null) {
        showAppSnack(context, 'تعذّر إنشاء صورة الإيصال');
        return;
      }

      final directory = await getTemporaryDirectory();
      final safeId = transfer.id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
      final file = File('${directory.path}/sham_cash_receipt_$safeId.png');
      await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);

      if (!context.mounted) return;
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'image/png')],
        text: _out ? 'إيصال حوالة مرسلة' : 'إيصال حوالة مستلمة',
      );
    } catch (_) {
      if (context.mounted) {
        showAppSnack(context, 'حدث خطأ أثناء تجهيز الإيصال للمشاركة');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bgColor,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: textPrimary,
                      size: 22,
                    ),
                    onPressed: () => Navigator.maybePop(context),
                  ),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: SingleChildScrollView(
                    child: RepaintBoundary(
                      key: _receiptKey,
                      child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 112,
                            height: 112,
                            decoration: BoxDecoration(
                              color: successCircleOuter,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: successCircleBorder,
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              color: successCheckColor,
                              size: 62,
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        const Text(
                          'نجحت!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _out
                              ? 'تم إرسال الحوالة بنجاح!'
                              : 'تم استلام الحوالة بنجاح!',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: textPrimary,
                            fontSize: 19,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 30),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 22,
                          ),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: cardBorderColor,
                              width: 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              _DetailRow(
                                label: _out ? 'اسم المستلم:' : 'اسم المرسل:',
                                value: _recipientName,
                              ),
                              const SizedBox(height: 24),
                              _DetailRow(
                                label: 'المبلغ:',
                                value: _amountText,
                                isLtrValue: true,
                              ),
                              const SizedBox(height: 24),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'الملاحظة:',
                                    style: TextStyle(
                                      color: textLabel,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      _note,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: textPrimary,
                                        fontSize: 15,
                                        height: 1.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryButtonColor,
                      foregroundColor: textPrimary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => _shareReceipt(context),
                    child: const Text(
                      'مشاركة الايصال',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLtrValue;

  const _DetailRow({
    required this.label,
    required this.value,
    this.isLtrValue = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: TransferSuccessScreen.textLabel,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Directionality(
            textDirection: isLtrValue ? TextDirection.ltr : TextDirection.rtl,
            child: Text(
              value,
              textAlign: TextAlign.left,
              style: const TextStyle(
                color: TransferSuccessScreen.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
