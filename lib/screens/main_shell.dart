import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/app_colors.dart';
import '../widgets/common_widgets.dart';
import 'account_screen.dart';
import 'home_screen.dart';
import 'services_screen.dart';
import 'transfers_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _go(int i) => setState(() => _index = i);

  static const _items = [
    _NavItem(icon: Iconsax.home_2, label: 'الرئيسية'),
    _NavItem(icon: null, label: 'التحويلات'),
    _NavItem(icon: Iconsax.card, label: 'الخدمات'),
    _NavItem(icon: Iconsax.user, label: 'حسابي'),
  ];

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(onOpenTransfers: () => _go(1), onOpenServices: () => _go(2)),
      TransfersScreen(onRestricted: () => _go(0)),
      const ServicesScreen(),
      const AccountScreen(),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        extendBody: true,
        body: IndexedStack(index: _index, children: pages),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: SizedBox(
          width: 76,
          height: 76,
          child: FloatingActionButton(
            onPressed: () => showAppSnack(context, 'ماسح رمز QR — قريباً'),
            backgroundColor: AppColors.primary,
            elevation: 0,
            shape: const CircleBorder(),
            child: const Icon(Iconsax.scan, size: 34, color: Colors.white),
          ),
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: Color(0xFF171A26),
            borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
          ),
          padding: const EdgeInsets.fromLTRB(8, 9, 8, 9),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                for (var i = 0; i < _items.length; i++) ...[
                  if (i == 2) const SizedBox(width: 70),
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
  final IconData? icon;
  final String label;
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.selected, required this.onTap});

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
        padding: const EdgeInsets.symmetric(vertical: 7.65),
        decoration: BoxDecoration(
          color: selected ? Colors.white10 : Colors.transparent,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            item.icon == null
                ? SvgPicture.asset(
                    'assets/icons/transfer.svg',
                    width: 25,
                    height: 25,
                    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                  )
                : Icon(item.icon, color: color, size: 25),
            const SizedBox(height: 4),
            Text(item.label, maxLines: 1, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
