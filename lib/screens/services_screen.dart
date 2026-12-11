import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../flows/wallet_flows.dart';
import '../widgets/common_widgets.dart';

/// 3) شاشة الخدمات — بنفس أسلوب الأزرار المربعة الدائرية الحواف.
class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // (أيقونة، عنوان، لون الأيقونة، عند الضغط). null = "قريباً"
    final money = <(IconData, String, Color, VoidCallback?)>[
      (Icons.send_rounded, 'تحويل أموال', AppColors.outgoing,
          () => WalletFlows.send(context)),
      (Icons.call_received_rounded, 'استلام', AppColors.incoming,
          () => WalletFlows.receive(context)),
      (Icons.swap_horiz_rounded, 'حوالات', Colors.white, null),
      (Icons.account_balance_rounded, 'بنوك', Colors.white, null),
      (Icons.currency_exchange_rounded, 'صرف عملات', Colors.white, null),
      (Icons.atm_rounded, 'سحب نقدي', Colors.white, null),
    ];
    final payments = <(IconData, String, Color, VoidCallback?)>[
      (Icons.receipt_long_rounded, 'فواتير', Colors.white, null),
      (Icons.layers_rounded, 'مدفوعات', Colors.white, null),
      (Icons.phone_android_rounded, 'شحن رصيد', Colors.white, null),
      (Icons.wifi_rounded, 'إنترنت', Colors.white, null),
      (Icons.credit_card_rounded, 'بطاقات', Colors.white, null),
      (Icons.storefront_rounded, 'متاجر', Colors.white, null),
    ];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 140),
        children: [
          const TopBar(),
          const SizedBox(height: 28),
          const Text(
            'الخدمات',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'كل خدمات محفظتك في مكان واحد',
            style: TextStyle(color: AppColors.textMuted, fontSize: 16),
          ),
          const SizedBox(height: 24),
          const _SectionTitle('الخدمات المالية'),
          _ServicesGrid(items: money),
          const SizedBox(height: 28),
          const _SectionTitle('الدفع والفواتير'),
          _ServicesGrid(items: payments),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ServicesGrid extends StatelessWidget {
  const _ServicesGrid({required this.items});

  final List<(IconData, String, Color, VoidCallback?)> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1,
        children: [
          for (final (icon, label, color, onTap) in items)
            Material(
              color: AppColors.circleButton,
              borderRadius: BorderRadius.circular(28),
              child: InkWell(
                borderRadius: BorderRadius.circular(28),
                onTap: onTap ??
                    () => showAppSnack(context, 'خدمة "$label" قريباً'),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: color, size: 32),
                    const SizedBox(height: 10),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
