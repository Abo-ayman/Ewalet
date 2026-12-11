import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../core/app_colors.dart';
import '../flows/wallet_flows.dart';
import '../models/transfer_model.dart';
import '../state/wallet_store.dart';
import '../widgets/common_widgets.dart';

extension _HomeScale on BuildContext {
  double _s(double px) => px * MediaQuery.sizeOf(this).width / 1080;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onOpenTransfers, this.onOpenServices});

  final VoidCallback? onOpenTransfers;
  final VoidCallback? onOpenServices;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Currency _currency = Currency.usd;
  bool _hidden = false;
  bool _english = false;

  String _tr(String ar, String en) => _english ? en : ar;

  @override
  Widget build(BuildContext context) {
    final store = WalletScope.of(context);
    final pad = MediaQuery.paddingOf(context);
    final scale = context._s;
    final dy = pad.top - scale(107);
    final topHeight = scale(1385) + dy;
    final recent = store.transfers.where((t) => t.currency == _currency).take(6).toList();

    return Stack(
      children: [
        Positioned.fill(
          child: ListView.builder(
            padding: EdgeInsets.fromLTRB(scale(37), topHeight + scale(20), scale(37), scale(245) + pad.bottom + scale(30)),
            itemCount: recent.length,
            itemBuilder: (context, index) => _transferTile(recent[index]),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: topHeight,
          child: _topSection(store, dy),
        ),
      ],
    );
  }

  Widget _circle(double size, Color color, IconData icon, double iconSize, VoidCallback onTap) {
    return Material(
      color: color,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.square(
          dimension: context._s(size),
          child: Icon(icon, size: context._s(iconSize), color: Colors.white),
        ),
      ),
    );
  }

  Widget _topSection(WalletStore store, double dy) {
    final s = context._s;
    final balance = store.balanceOf(_currency);
    final pending = store.pendingOf(_currency);

    return ColoredBox(
      color: AppColors.background,
      child: Column(
        children: [
          Container(
            height: s(970) + dy,
            padding: EdgeInsets.fromLTRB(s(36), s(142) + dy, s(36), s(42)),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF47557C), Color(0xFF556691), Color(0xFF404B6E)],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(s(120))),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _circle(118, AppColors.primary, Iconsax.empty_wallet, 62,
                        () => setState(() => _english = !_english)),
                    _currencyToggle(),
                    _circle(122, Colors.white24, Iconsax.notification, 64,
                        () => showAppSnack(context, _tr('لا توجد إشعارات جديدة', 'No new notifications'))),
                  ],
                ),
                SizedBox(height: s(85)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: s(32)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_tr('إجمالي الرصيد', 'Total balance'),
                                style: TextStyle(fontFamily: 'Tajawal', fontSize: s(48), color: AppColors.textPrimary, height: 1.25)),
                            SizedBox(height: s(30)),
                            Text(
                              _hidden ? '••••••' : '${_currency.code} ${Fmt.amount(balance)}',
                              textDirection: TextDirection.ltr,
                              style: TextStyle(fontFamily: 'Tajawal', fontSize: s(76), color: AppColors.textPrimary, fontWeight: FontWeight.w700, height: 1.25),
                            ),
                            SizedBox(height: s(15)),
                            Text(
                              '${_hidden ? '••' : Fmt.amount(pending)} ${_tr('رصيد مُعلَّق', 'pending balance')}',
                              style: TextStyle(fontFamily: 'Tajawal', fontSize: s(44), color: AppColors.textSecondary, height: 1.25),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(() => _hidden = !_hidden),
                        child: Container(
                          width: s(118),
                          height: s(118),
                          decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(s(34))),
                          child: Icon(_hidden ? Iconsax.eye : Iconsax.eye_slash, size: s(58), color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    _action(Iconsax.send_2, _tr('استلام', 'Receive'), AppColors.incoming,
                        () => WalletFlows.receive(context, currency: _currency), rotateIcon: true),
                    SizedBox(width: s(50)),
                    _action(Iconsax.send_2, _tr('إرسال', 'Send'), AppColors.outgoing,
                        () => WalletFlows.send(context, currency: _currency)),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: s(42)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: s(23)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _service(Iconsax.star_1, _tr('خدماتي', 'My services'), widget.onOpenServices),
                _service(Iconsax.convert_card, _tr('حوالات', 'Remittance'), widget.onOpenTransfers),
                _service(Iconsax.layer, _tr('مدفوعات', 'Payments'), () => showAppSnack(context, 'المدفوعات قريباً')),
                _service(Iconsax.receipt_2, _tr('فواتير', 'Bills'), () => showAppSnack(context, 'الفواتير قريباً')),
                _service(Iconsax.bank, _tr('بنوك', 'Banks'), () => showAppSnack(context, 'البنوك قريباً')),
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: EdgeInsets.fromLTRB(s(37), 0, s(37), s(10)),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(_tr('آخر التحويلات', 'Recent transfers'),
                  style: TextStyle(fontFamily: 'Tajawal', fontSize: s(48), color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _service(IconData icon, String label, VoidCallback? onTap) {
    final s = context._s;
    return Column(
      children: [
        _circle(171, AppColors.circleButton, icon, 70,
            onTap ?? () => showAppSnack(context, 'خدمة "$label" قريباً')),
        SizedBox(height: s(15)),
        Text(label, style: TextStyle(fontFamily: 'Tajawal', fontSize: s(32), color: AppColors.textPrimary)),
      ],
    );
  }

  Widget _currencyToggle() {
    final s = context._s;
    Widget item(Currency currency) => Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _currency = currency),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _currency == currency ? Colors.white24 : Colors.transparent,
            borderRadius: BorderRadius.circular(s(80)),
          ),
          child: Text(
            currency == Currency.syp ? _tr('ليرة', 'SYP') : _tr('دولار', 'USD'),
            style: TextStyle(fontFamily: 'Tajawal', fontSize: s(36), color: Colors.white),
          ),
        ),
      ),
    );

    return Container(
      width: s(408),
      height: s(140),
      padding: EdgeInsets.all(s(11)),
      decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(s(80))),
      child: Row(children: [item(Currency.syp), item(Currency.usd)]),
    );
  }

  Widget _action(IconData icon, String label, Color color, VoidCallback onTap, {bool rotateIcon = false}) {
    final s = context._s;
    return Expanded(
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          fixedSize: Size.fromHeight(s(180)),
          padding: EdgeInsets.zero,
          backgroundColor: Colors.white.withOpacity(0.04),
          side: const BorderSide(color: Colors.white24),
          shape: const StadiumBorder(),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Transform.rotate(
              angle: rotateIcon ? math.pi : 0,
              child: Icon(icon, color: color, size: s(70.4)),
            ),
            SizedBox(height: s(8)),
            Text(label, style: TextStyle(fontFamily: 'Tajawal', fontSize: s(39.6), color: color, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _transferTile(Transfer transfer) {
    final s = context._s;
    final color = transfer.isOutgoing ? AppColors.outgoing : AppColors.incoming;
    return Container(
      height: s(170),
      margin: EdgeInsets.only(bottom: s(25)),
      padding: EdgeInsets.symmetric(horizontal: s(40)),
      decoration: BoxDecoration(
        color: const Color(0xFF23273A),
        border: Border.all(color: Colors.white12),
        borderRadius: BorderRadius.circular(s(48)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(s(48)),
        onTap: () => WalletFlows.openAccount(context, transfer.account, currency: transfer.currency),
        onLongPress: () => WalletFlows.openReceipt(context, transfer),
        child: Row(
          children: [
            Expanded(
              child: VerifiedName(
                name: transfer.name,
                verified: transfer.account.verified,
                iconSize: s(34),
                style: TextStyle(fontFamily: 'Tajawal', fontSize: s(42), color: AppColors.textPrimary),
              ),
            ),
            Row(
              textDirection: TextDirection.ltr,
              children: [
                Icon(transfer.isOutgoing ? Iconsax.arrow_up_3 : Iconsax.arrow_down, color: color, size: s(42)),
                SizedBox(width: s(16)),
                Text('${transfer.currency.code} ${Fmt.amount(transfer.amount)}',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(fontFamily: 'Tajawal', fontSize: s(42), color: color)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
