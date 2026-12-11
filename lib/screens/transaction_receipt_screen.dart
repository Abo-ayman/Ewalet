import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class TransactionReceiptScreen extends StatefulWidget {
  final String operationType, transactionId, transactionDateTime;
  final String senderName, senderAccountLast4, recipientName, recipientAccountLast4;
  final String amountText, note, createdDate;
  final VoidCallback? onBack, onExportReceipt, onShareReceipt;
  final bool autoShare;
  const TransactionReceiptScreen({
    super.key, required this.operationType, required this.transactionId,
    required this.transactionDateTime, required this.senderName,
    required this.senderAccountLast4, required this.recipientName,
    required this.recipientAccountLast4, required this.amountText,
    this.note = '-', required this.createdDate, this.onBack,
    this.onExportReceipt, this.onShareReceipt, this.autoShare = false,
  });

  static const bgColor = Color(0xFF1A1E29);
  static const cardColor = Color(0xFF232937);
  static const cardBorderColor = Color(0xFF2D3446);
  static const dividerColor = Color(0xFF333B4D);
  static const primaryButtonColor = Color(0xFF6B8DD6);
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFFA0A7B8);
  static const outlineButtonBorder = Color(0xFF4A5368);

  @override
  State<TransactionReceiptScreen> createState() => _TransactionReceiptScreenState();
}

class _TransactionReceiptScreenState extends State<TransactionReceiptScreen> {
  final GlobalKey _receiptKey = GlobalKey();
  bool _sharing = false, _autoShareStarted = false;

  @override
  void initState() {
    super.initState();
    if (widget.autoShare) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_autoShareStarted) {
          _autoShareStarted = true;
          _shareReceipt();
        }
      });
    }
  }

  String _masked(String account) {
    if (account.contains('*')) return account;
    final clean = account.trim();
    return '************${clean.length > 4 ? clean.substring(clean.length - 4) : clean}';
  }

  Future<void> _shareReceipt() async {
    if (_sharing) return;
    if (widget.onShareReceipt != null) {
      widget.onShareReceipt!.call();
      return;
    }
    setState(() => _sharing = true);
    try {
      final object = _receiptKey.currentContext?.findRenderObject();
      if (object is! RenderRepaintBoundary) throw StateError('Receipt not ready');
      final image = await object.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (data == null) throw StateError('PNG encoding failed');
      final dir = await getTemporaryDirectory();
      final safeId = widget.transactionId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
      final file = File('${dir.path}/sham_cash_receipt_$safeId.png');
      await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
      if (!mounted) return;
      await Share.shareXFiles([XFile(file.path, mimeType: 'image/png')], text: widget.operationType);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر تجهيز صورة الإيصال للمشاركة')),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final note = widget.note.trim();
    final emptyNote = note.isEmpty || note == '-';
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: TransactionReceiptScreen.bgColor,
        body: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
              child: Row(children: [
                IconButton(
                  padding: EdgeInsets.zero, constraints: const BoxConstraints(),
                  icon: const Icon(Icons.arrow_back_ios, color: TransactionReceiptScreen.textPrimary, size: 22),
                  onPressed: widget.onBack ?? () => Navigator.maybePop(context),
                ),
                const SizedBox(width: 14),
                const Text('العملية', style: TextStyle(fontFamily: 'Tajawal',
                  color: TransactionReceiptScreen.textPrimary, fontSize: 22, fontWeight: FontWeight.bold)),
              ]),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                child: RepaintBoundary(
                  key: _receiptKey,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: TransactionReceiptScreen.cardColor, borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: TransactionReceiptScreen.cardBorderColor),
                      ),
                      child: Stack(alignment: Alignment.center, children: [
                        IgnorePointer(child: Opacity(opacity: 0.075,
                          child: Image.asset('assets/images/logo_watermark.png',
                            width: 210, height: 210, fit: BoxFit.contain))),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                Image.asset('assets/images/logo.png', width: 29, height: 29, fit: BoxFit.contain),
                                const SizedBox(width: 10),
                                const Text('ShamCash', style: TextStyle(fontFamily: 'Tajawal',
                                  color: TransactionReceiptScreen.textPrimary, fontSize: 19, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                              ]),
                            ),
                            const SizedBox(height: 18),
                            const Divider(color: TransactionReceiptScreen.dividerColor, height: 1, thickness: 1),
                            const SizedBox(height: 20),
                            _ReceiptRow(label: 'العملية', value: widget.operationType),
                            const SizedBox(height: 18),
                            _ReceiptRow(label: 'رقم العملية', value: widget.transactionId, mono: true),
                            const SizedBox(height: 18),
                            _ReceiptRow(label: 'تاريخ العملية', value: widget.transactionDateTime, mono: true),
                            const SizedBox(height: 18),
                            _ReceiptRow(label: 'اسم المرسل', value: widget.senderName),
                            const SizedBox(height: 18),
                            _ReceiptRow(label: 'حساب المرسل', value: _masked(widget.senderAccountLast4), mono: true),
                            const SizedBox(height: 18),
                            _ReceiptRow(label: 'اسم المستلم', value: widget.recipientName),
                            const SizedBox(height: 18),
                            _ReceiptRow(label: 'حساب المستلم', value: _masked(widget.recipientAccountLast4), mono: true),
                            const SizedBox(height: 18),
                            _ReceiptRow(label: 'المبلغ', value: widget.amountText, mono: true),
                            const SizedBox(height: 18),
                            _ReceiptRow(label: 'الملاحظة', value: emptyNote ? '-' : note,
                              mono: emptyNote, multiline: !emptyNote),
                            const SizedBox(height: 20),
                            const Divider(color: TransactionReceiptScreen.dividerColor, height: 1, thickness: 1),
                            const SizedBox(height: 14),
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                              const Flexible(child: Text('تم الإنشاء عبر شام كاش',
                                style: TextStyle(fontFamily: 'Tajawal', color: TransactionReceiptScreen.textSecondary,
                                  fontSize: 12, fontWeight: FontWeight.w500))),
                              const SizedBox(width: 8),
                              Flexible(child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(widget.createdDate, textAlign: TextAlign.left,
                                  style: GoogleFonts.robotoMono(
                                    color: TransactionReceiptScreen.textSecondary, fontSize: 10, fontWeight: FontWeight.w500)),
                              )),
                            ]),
                          ]),
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
              child: SizedBox(
                height: 52, width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: TransactionReceiptScreen.primaryButtonColor,
                    foregroundColor: TransactionReceiptScreen.textPrimary, elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  onPressed: _sharing ? null : _shareReceipt,
                  icon: _sharing
                    ? const SizedBox(width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: TransactionReceiptScreen.textPrimary))
                    : const Icon(Icons.share_rounded, size: 19),
                  label: Text(_sharing ? 'جارٍ تجهيز الإيصال...' : 'مشاركة الإيصال',
                    style: const TextStyle(fontFamily: 'Tajawal', fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({required this.label, required this.value, this.mono = false, this.multiline = false});
  final String label, value;
  final bool mono, multiline;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: multiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
    children: [
      SizedBox(width: 104, child: Text(label, style: const TextStyle(fontFamily: 'Tajawal',
        color: TransactionReceiptScreen.textSecondary, fontSize: 13, fontWeight: FontWeight.w500))),
      const SizedBox(width: 8),
      Expanded(child: Directionality(
        textDirection: mono ? TextDirection.ltr : TextDirection.rtl,
        child: Text(value, textAlign: mono ? TextAlign.left : TextAlign.right, softWrap: true,
          style: mono
            ? GoogleFonts.robotoMono(color: TransactionReceiptScreen.textPrimary, fontSize: 11.5,
                fontWeight: FontWeight.w500, height: multiline ? 1.55 : 1.35)
            : TextStyle(fontFamily: 'Tajawal', color: TransactionReceiptScreen.textPrimary,
                fontSize: 14, fontWeight: FontWeight.w500, height: multiline ? 1.55 : 1.35)),
      )),
    ],
  );
}
