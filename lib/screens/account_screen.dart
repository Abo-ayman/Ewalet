import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_colors.dart';
import '../models/transfer_model.dart';
import '../state/wallet_store.dart';
import '../widgets/common_widgets.dart';

/// 4) شاشة حسابي — بيانات وهمية للمستخدم + الأرصدة + الإعدادات.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = WalletScope.of(context);
    final me = store.currentUser;

    Future<void> editDemoName() async {
      final controller = TextEditingController(text: me.name);
      final updatedName = await showDialog<String>(
        context: context,
        builder: (dialogContext) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: AppColors.surface,
            title: const Text('تعديل الاسم',
                style: TextStyle(color: AppColors.textPrimary)),
            content: TextField(
              controller: controller,
              autofocus: true,
              maxLength: 40,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                hintText: 'أدخل الاسم الجديد',
                hintStyle: TextStyle(color: AppColors.textMuted),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(dialogContext).pop(controller.text),
                child: const Text('حفظ'),
              ),
            ],
          ),
        ),
      );
      controller.dispose();
      if (!context.mounted || updatedName == null) return;
      if (updatedName.trim().isEmpty) {
        showAppSnack(context, 'الاسم لا يمكن أن يكون فارغاً');
        return;
      }
      store.updateCurrentUserName(updatedName);
      showAppSnack(context, 'تم تحديث الاسم');
    }
    final sent = store.transfers.where((t) => t.isOutgoing).length;
    final received = store.transfers.length - sent;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 140),
        children: [
          const TopBar(),
          const SizedBox(height: 24),

          // الصورة + الاسم + رقم الحساب
          GestureDetector(
            onLongPress: editDemoName,
            child: Center(
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  color: AppColors.avatarBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary, width: 2),
                ),
                child: const Icon(Icons.person_rounded,
                    color: AppColors.primary, size: 70),
              ),
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onLongPress: editDemoName,
            child: Center(
              child: VerifiedName(
                name: me.name,
                verified: me.verified,
                iconSize: 26,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  me.maskedNumber,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 16,
                    letterSpacing: 1.2,
                  ),
                ),
                IconButton(
                  tooltip: 'نسخ رقم الحساب',
                  icon: const Icon(Icons.copy_rounded,
                      color: AppColors.primaryLight, size: 20),
                  onPressed: () async {
                    await Clipboard.setData(
                        ClipboardData(text: me.accountNumber));
                    if (!context.mounted) return;
                    showAppSnack(context, 'تم نسخ رقم الحساب');
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // الأرصدة
          Row(
            children: [
              for (final c in Currency.values) ...[
                if (c != Currency.values.first) const SizedBox(width: 14),
                Expanded(
                  child: _StatCard(
                    title: c.fullName,
                    value: '${Fmt.amount(store.balanceOf(c))} ${c.symbol}',
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),

          // الإحصائيات
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'حوالات مرسلة',
                  value: '$sent',
                  valueColor: AppColors.outgoing,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _StatCard(
                  title: 'حوالات مستلمة',
                  value: '$received',
                  valueColor: AppColors.incoming,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // وضع التقييد
          const _RestrictionModeTile(),
          const SizedBox(height: 14),

          // الإعدادات
          _SettingsGroup(
            items: [
              (Icons.person_outline_rounded, 'المعلومات الشخصية', null),
              (Icons.lock_outline_rounded, 'الأمان وكلمة المرور', null),
              (Icons.notifications_none_rounded, 'الإشعارات', null),
              (Icons.language_rounded, 'اللغة', null),
              (Icons.headset_mic_outlined, 'المساعدة والدعم', null),
            ],
          ),
          const SizedBox(height: 14),
          _SettingsGroup(
            items: [
              (
                Icons.restart_alt_rounded,
                'إعادة ضبط البيانات التجريبية',
                () {
                  WalletScope.read(context).reset();
                  showAppSnack(context, 'تمت إعادة البيانات التجريبية');
                },
              ),
            ],
          ),
          const SizedBox(height: 14),
          _SettingsGroup(
            danger: true,
            items: [
              (Icons.logout_rounded, 'تسجيل الخروج', null),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    this.valueColor = AppColors.textPrimary,
  });

  final String title;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: valueColor,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.items, this.danger = false});

  /// (أيقونة، عنوان، عند الضغط). null = "قريباً"
  final List<(IconData, String, VoidCallback?)> items;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.outgoing : AppColors.textPrimary;

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.surfaceBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              const Divider(
                height: 1,
                indent: 20,
                endIndent: 20,
                color: AppColors.surfaceBorder,
              ),
            InkWell(
              onTap: items[i].$3 ??
                  () => showAppSnack(context, '"${items[i].$2}" قريباً'),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.input,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(items[i].$1, color: color, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        items[i].$2,
                        style: TextStyle(color: color, fontSize: 17),
                      ),
                    ),
                    if (!danger)
                      const Icon(Icons.arrow_forward_ios_rounded,
                          color: AppColors.textMuted, size: 16),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}


class _RestrictionModeTile extends StatelessWidget {
  const _RestrictionModeTile();

  @override
  Widget build(BuildContext context) {
    final store = WalletScope.of(context);
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.surfaceBorder),
      ),
      child: SwitchListTile(
        secondary: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.input,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.lock_clock_rounded, color: AppColors.outgoing, size: 24),
        ),
        title: const Text('وضع التقييد', style: TextStyle(color: AppColors.textPrimary, fontSize: 17)),
        subtitle: Text(
          store.restrictedMode ? 'مفعّل — يمنع تنفيذ الحوالات' : 'متوقف',
          style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
        value: store.restrictedMode,
        activeColor: AppColors.outgoing,
        onChanged: store.setRestrictedMode,
      ),
    );
  }
}
