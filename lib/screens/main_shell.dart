import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../widgets/common_widgets.dart';
import 'account_screen.dart';
import 'home_screen.dart';
import 'services_screen.dart';
import 'transfers_screen.dart';

/// الهيكل الرئيسي: 4 تبويبات + زر المسح الدائري في المنتصف.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _go(int i) => setState(() => _index = i);

  // الترتيب من اليمين لليسار بسبب RTL
  static const _items = [
    _NavItem(icon: Icons.home_outlined, label: 'الرئيسية'),
    _NavItem(icon: Icons.currency_exchange_rounded, label: 'التحويلات'),
    _NavItem(icon: Icons.credit_card_rounded, label: 'الخدمات'),
    _NavItem(icon: Icons.person_outline_rounded, label: 'حسابي'),
  ];

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(onOpenTransfers: () => _go(1), onOpenServices: () => _go(2)),
      const TransfersScreen(),
      const ServicesScreen(),
      const AccountScreen(),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        extendBody: true, // المحتوى يمر تحت الشريط كما في التصميم
        body: IndexedStack(index: _index, children: pages),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: SizedBox(
          width: 92,
          height: 92,
          child: FloatingActionButton(
            onPressed: () => showAppSnack(context, 'ماسح رمز QR — قريباً'),
            backgroundColor: AppColors.primary,
            elevation: 0,
            shape: const CircleBorder(),
            child: const Icon(Icons.qr_code_scanner_rounded,
                size: 40, color: Colors.white),
          ),
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: AppColors.navBar,
            borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
          ),
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                for (var i = 0; i < _items.length; i++) ...[
                  if (i == 2) const SizedBox(width: 84), // مكان زر المسح
                  Expanded(
                    child: _NavButton(
                      item: _items[i],
                      selected: _index == i,
                      onTap: () => _go(i),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({required this.icon, required this.label});
  final IconData icon;
  final String label;
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primaryLight : AppColors.textPrimary;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.navSelectedBg : Colors.transparent,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(item.icon, color: color, size: 30),
            const SizedBox(height: 4),
            Text(
              item.label,
              maxLines: 1,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
