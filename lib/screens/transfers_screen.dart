import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../flows/wallet_flows.dart';
import '../models/transfer_model.dart';
import '../state/wallet_store.dart';
import '../widgets/common_widgets.dart';

/// فلتر زر "متقدم".
enum _Filter {
  all('كل الحوالات'),
  outgoing('المرسلة'),
  incoming('المستلمة');

  const _Filter(this.label);
  final String label;
}

/// 2) شاشة سجل الحوالات.
/// - ضغطة واحدة: استعراض الحساب (نافذة تحويل أموال).
/// - ضغط مطوّل: الإيصال.
class TransfersScreen extends StatefulWidget {
  const TransfersScreen({super.key});

  @override
  State<TransfersScreen> createState() => _TransfersScreenState();
}

class _TransfersScreenState extends State<TransfersScreen> {
  _Filter _filter = _Filter.all;

  Future<void> _pickFilter() async {
    final picked = await showAppSheet<_Filter>(
      context,
      (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHandle(),
          const Text(
            'تصفية الحوالات',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          for (final f in _Filter.values)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 28),
              title: Text(
                f.label,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                ),
              ),
              trailing: f == _filter
                  ? const Icon(Icons.check_rounded,
                      color: AppColors.primaryLight)
                  : null,
              onTap: () => Navigator.of(ctx).pop(f),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
    if (picked != null) setState(() => _filter = picked);
  }

  @override
  Widget build(BuildContext context) {
    final store = WalletScope.of(context);
    final list = store.transfers.where((t) {
      return switch (_filter) {
        _Filter.all => true,
        _Filter.outgoing => t.isOutgoing,
        _Filter.incoming => !t.isOutgoing,
      };
    }).toList();

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(18, 10, 18, 0),
            child: TopBar(iconSize: 45),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 16, 8),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded,
                    color: AppColors.textMuted, size: 20),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'اضغط مطولاً لعرض الإيصال',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 17),
                  ),
                ),
                TextButton(
                  onPressed: _pickFilter,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                  child: Text(
                    _filter == _Filter.all ? 'متقدم' : _filter.label,
                    style: const TextStyle(
                      color: AppColors.primaryLight,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(
                    child: Text(
                      'لا توجد تحويلات',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 18),
                    ),
                  )
                : ListView.separated(
                    clipBehavior: Clip.hardEdge,
                    padding: const EdgeInsets.fromLTRB(0, 0, 0, 140),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    // نستخدم context الشاشة (وليس context العنصر) في التنقل
                    itemBuilder: (_, i) {
                      final t = list[i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: _TransferCard(
                          transfer: t,
                          onTap: () => WalletFlows.openAccount(
                            context,
                            t.account,
                            currency: t.currency,
                          ),
                          onLongPress: () => WalletFlows.openReceipt(context, t),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _TransferCard extends StatelessWidget {
  const _TransferCard({
    required this.transfer,
    this.onTap,
    this.onLongPress,
  });

  final Transfer transfer;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final color = transfer.isOutgoing ? AppColors.outgoing : AppColors.incoming;
    final sign = transfer.isOutgoing ? '–' : '+';

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.surfaceBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            children: [
              // يمين: الاسم والمبلغ
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VerifiedName(
                      name: transfer.name,
                      verified: transfer.account.verified,
                      iconSize: 18,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$sign ${Fmt.amount(transfer.amount)} ${transfer.currency.symbol}',
                      style: TextStyle(
                        color: color,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // يسار: رقم العملية والتاريخ
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '#${transfer.id}',
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    Fmt.dateTime(transfer.date),
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
