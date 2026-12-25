import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/transfer_model.dart';

/// رسالة سريعة أسفل الشاشة.
void showAppSnack(BuildContext context, String message, {Color? color, Duration duration = const Duration(seconds: 4)}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message, style: const TextStyle(fontSize: 16)),
      backgroundColor: color ?? AppColors.circleButton,
      duration: duration,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}

/// يفتح نافذة سفلية بتصميم التطبيق، وترتفع تلقائياً فوق الكيبورد.
Future<T?> showAppSheet<T>(
  BuildContext context,
  WidgetBuilder builder, {
  double? heightFactor,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.sheet,
    barrierColor: Colors.black.withOpacity(0.7),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
    ),
    builder: (ctx) => Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: heightFactor == null
            ? builder(ctx)
            : SizedBox(
                height: (MediaQuery.of(ctx).size.height -
                        MediaQuery.viewInsetsOf(ctx).bottom) *
                    heightFactor,
                child: builder(ctx),
              ),
      ),
    ),
  );
}

/// الشَّرطة الصغيرة أعلى النوافذ السفلية.
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 64,
        height: 6,
        margin: const EdgeInsets.only(top: 12, bottom: 20),
        decoration: BoxDecoration(
          color: AppColors.textMuted.withOpacity(0.5),
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }
}

/// زر دائري (الجرس / المحفظة) أعلى الشاشات.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.background = AppColors.circleButton,
    this.size = 60,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final Color background;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, color: Colors.white, size: size * 0.48),
        ),
      ),
    );
  }
}

/// الصف العلوي المشترك: المحفظة يميناً، الجرس يساراً، وعنصر اختياري في الوسط.
class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    this.center,
    this.onWalletTap,
    this.onNotificationsTap,
    this.notificationsBackground = AppColors.circleButton,
    this.iconSize = 60,
  });

  final Widget? center;
  final VoidCallback? onWalletTap;
  final VoidCallback? onNotificationsTap;
  final Color notificationsBackground;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleIconButton(
          icon: Icons.account_balance_wallet_outlined,
          background: AppColors.primaryLight,
          size: iconSize,
          onTap: onWalletTap,
        ),
        Expanded(child: Center(child: center ?? const SizedBox.shrink())),
        CircleIconButton(
          icon: Icons.notifications_none_rounded,
          background: notificationsBackground,
          size: iconSize,
          onTap: onNotificationsTap ??
              () => showAppSnack(context, 'لا توجد إشعارات جديدة'),
        ),
      ],
    );
  }
}

/// الزر الأزرق العريض (تأكيد / إرسال / التالي).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AppColors.primary,
    this.height = 60,
  });

  final String label;

  /// إذا كان null يظهر الزر معطّلاً.
  final VoidCallback? onPressed;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          disabledBackgroundColor: color.withOpacity(0.35),
          disabledForegroundColor: Colors.white60,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

/// حقل إدخال بعنوان فوقه — بنفس شكل "المبلغ المحول" و"ملاحظة".
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.hint,
    required this.controller,
    this.label,
    this.keyboardType,
    this.maxLines = 1,
    this.minLines,
    this.errorText,
    this.autofocus = false,
    this.onChanged,
    this.textInputAction,
  });

  final String hint;
  final TextEditingController controller;
  final String? label;
  final TextInputType? keyboardType;
  final int? maxLines;
  final int? minLines;
  final String? errorText;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
        ],
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          minLines: minLines,
          autofocus: autofocus,
          onChanged: onChanged,
          textInputAction: textInputAction,
          cursorColor: AppColors.primaryLight,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 16),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:
                const TextStyle(color: AppColors.textMuted, fontSize: 16),
            errorText: errorText,
            filled: true,
            fillColor: AppColors.input,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
            border: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

/// اختيار العملة: [ليرة سورية] [دولار أمريكي].
class CurrencySelector extends StatelessWidget {
  const CurrencySelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final Currency value;
  final ValueChanged<Currency> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final c in Currency.values) ...[
          if (c != Currency.values.first) const SizedBox(width: 14),
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(c),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: value == c ? AppColors.primary : AppColors.input,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Text(
                  c.fullName,
                  style: TextStyle(
                    color: value == c ? Colors.white : AppColors.textMuted,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// اسم مع علامة التوثيق الزرقاء (إن وُجدت).
class VerifiedName extends StatelessWidget {
  const VerifiedName({
    super.key,
    required this.name,
    required this.verified,
    this.style,
    this.iconSize = 20,
  });

  final String name;
  final bool verified;
  final TextStyle? style;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        if (verified) ...[
          const SizedBox(width: 6),
          Icon(Icons.verified, color: AppColors.verified, size: iconSize),
        ],
      ],
    );
  }
}
