import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../flows/wallet_flows.dart';
import '../models/transfer_model.dart';
import '../state/wallet_store.dart';
import '../widgets/common_widgets.dart';

/// 1) الشاشة الرئيسية.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onOpenTransfers, this.onOpenServices});

  /// الانتقال لتبويب الحوالات (زر "حوالات" و"عرض الكل").
  final VoidCallback? onOpenTransfers;

  /// الانتقال لتبويب الخدمات (زر "خدماتي").
  final VoidCallback? onOpenServices;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Currency _currency = Currency.usd;
  bool _hidden = false;

  @override
  Widget build(BuildContext context) {
    final store = WalletScope.of(context);
    final recent = store.transfers
        .where((t) => t.currency == _currency)
        .take(5)
        .toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildBalanceCard(store)),
        const SliverToBoxAdapter(child: SizedBox(height: 22)),
        SliverToBoxAdapter(
          child: _QuickActions(
            actions: [
              (Icons.star_rounded, 'خدماتي', widget.onOpenServices),
              (Icons.swap_horiz_rounded, 'حوالات', widget.onOpenTransfers),
              (Icons.layers_rounded, 'مدفوعات', null),
              (Icons.receipt_long_rounded, 'فواتير', null),
              (Icons.account_balance_rounded, 'بنوك', null),
            ],
          ),
        ),

        // عنوان "آخر التحويلات"
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 30, 10, 10),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'آخر التحويلات',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: widget.onOpenTransfers,
                  child: const Text(
                    'عرض الكل',
                    style: TextStyle(
                      color: AppColors.primaryLight,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        if (recent.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Center(
                child: Text(
                  'لا توجد تحويلات بال${_currency.label} بعد',
                  style:
                      const TextStyle(color: AppColors.textMuted, fontSize: 17),
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            sliver: SliverList.separated(
              itemCount: recent.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              // نستخدم context الشاشة (وليس context العنصر) في التنقل
              itemBuilder: (_, i) {
                final t = recent[i];
                return _RecentTransferTile(
                  transfer: t,
                  onTap: () => WalletFlows.openAccount(
                    context,
                    t.account,
                    currency: t.currency,
                  ),
                  onLongPress: () => WalletFlows.openReceipt(context, t),
                );
              },
            ),
          ),

        // مسافة حتى لا يغطي الشريطُ السفلي آخرَ عنصر
        const SliverToBoxAdapter(child: SizedBox(height: 140)),
      ],
    );
  }

  // ---------------- بطاقة الرصيد ----------------
  Widget _buildBalanceCard(WalletStore store) {
    final balance = store.balanceOf(_currency);
    final pending = store.pendingOf(_currency);

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.balanceTop, AppColors.balanceBottom],
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(56)),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TopBar(
                notificationsBackground: Colors.white.withOpacity(0.18),
                center: _CurrencyToggle(
                  value: _currency,
                  onChanged: (c) => setState(() => _currency = c),
                ),
              ),
              const SizedBox(height: 40),
              const Text(
                'إجمالي الرصيد',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 22),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _hidden
                          ? '${_currency.code} ••••'
                          : '${_currency.code} ${Fmt.amount(balance)}',
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 40,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Material(
                    color: Colors.white.withOpacity(0.22),
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => setState(() => _hidden = !_hidden),
                      child: SizedBox(
                        width: 58,
                        height: 58,
                        child: Icon(
                          _hidden
                              ? Icons.visibility_rounded
                              : Icons.visibility_off_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${_hidden ? '••' : Fmt.amount(pending)} رصيد مُعلَّق',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 40),
              Row(
                children: [
                  Expanded(
                    child: _PillActionButton(
                      label: 'استلام',
                      icon: Icons.change_history_rounded,
                      color: AppColors.incoming,
                      onTap: () =>
                          WalletFlows.receive(context, currency: _currency),
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: _PillActionButton(
                      label: 'إرسال',
                      icon: Icons.send_outlined,
                      color: AppColors.outgoing,
                      onTap: () =>
                          WalletFlows.send(context, currency: _currency),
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

// ---------------- مبدّل العملة (ليرة / دولار) ----------------
class _CurrencyToggle extends StatelessWidget {
  const _CurrencyToggle({required this.value, required this.onChanged});

  final Currency value;
  final ValueChanged<Currency> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.25),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final c in Currency.values)
            GestureDetector(
              onTap: () => onChanged(c),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 92,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: value == c
                      ? Colors.white.withOpacity(0.35)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(34),
                ),
                alignment: Alignment.center,
                child: Text(
                  c.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------- زرّا إرسال / استلام ----------------
class _PillActionButton extends StatelessWidget {
  const _PillActionButton({
    required this.label,
    required this.icon,
    required this.color,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withOpacity(0.12),
      shape: StadiumBorder(
        side: BorderSide(color: Colors.white.withOpacity(0.25), width: 1.5),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 34),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- الأزرار السريعة ----------------
class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.actions});

  /// (أيقونة، عنوان، عند الضغط). إذا كان الضغط null تظهر رسالة "قريباً".
  final List<(IconData, String, VoidCallback?)> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          for (final (icon, label, onTap) in actions)
            Expanded(
              child: Column(
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Material(
                        color: AppColors.circleButton,
                        shape: CircleBorder(
                          side:
                              BorderSide(color: Colors.white.withOpacity(0.08)),
                        ),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onTap ??
                              () => showAppSnack(context, 'خدمة "$label" قريباً'),
                          child: Icon(icon, color: Colors.white, size: 30),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    label,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------- عنصر "آخر التحويلات" ----------------
class _RecentTransferTile extends StatelessWidget {
  const _RecentTransferTile({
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

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.surfaceBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: VerifiedName(
                    name: transfer.name,
                    verified: transfer.account.verified,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // المبلغ + السهم (LTR حتى يبقى السهم على اليسار)
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      transfer.isOutgoing
                          ? Icons.upload_rounded
                          : Icons.download_rounded,
                      color: color,
                      size: 26,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${transfer.currency.code} ${Fmt.amount(transfer.amount)}',
                      style: TextStyle(
                        color: color,
                        fontSize: 21,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
