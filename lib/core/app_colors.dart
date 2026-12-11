import 'package:flutter/material.dart';

/// ألوان التطبيق — مستخرجة تقريبياً من تصاميم المصمم.
/// إذا كانت لديك القيم الدقيقة من المصمم، عدّلها هنا فقط.
class AppColors {
  AppColors._();

  // الخلفيات والأسطح
  static const Color background = Color(0xFF1C1F2E);
  static const Color sheet = Color(0xFF1E2232); // النوافذ السفلية
  static const Color dialog = Color(0xFF181D2A); // نافذة التأكيد
  static const Color surface = Color(0xFF222739); // بطاقات القوائم
  static const Color surfaceBorder = Color(0xFF353B50);
  static const Color input = Color(0xFF2D3142); // حقول الإدخال
  static const Color circleButton = Color(0xFF3A3F50);
  static const Color avatarBg = Color(0xFF283250);
  static const Color navBar = Color(0xFF1F2333);
  static const Color navSelectedBg = Color(0xFF282D3E);

  // الألوان الأساسية
  static const Color primary = Color(0xFF6380CC);
  static const Color primaryLight = Color(0xFF7D97DD);
  static const Color verified = Color(0xFF3B8BF6); // علامة التوثيق الزرقاء

  // النصوص
  static const Color textPrimary = Color(0xFFF2F3F5);
  static const Color textSecondary = Color(0xFFC5C8D2);
  static const Color textMuted = Color(0xFF9EA3B2);
  static const Color outline = Color(0xFFC9CBD2);

  // الحوالات
  static const Color outgoing = Color(0xFFE5534B); // أحمر — إرسال
  static const Color incoming = Color(0xFF2E9E86); // أخضر — استلام

  // شاشة النجاح / الإيصال
  static const Color successFill = Color(0xFF233640);
  static const Color successAccent = Color(0xFF1F6B60);
  static const Color receiptCard = Color(0xFF2A3247);
  static const Color receiptBorder = Color(0xFF3A4258);

  // تدرّج بطاقة الرصيد في الرئيسية
  static const Color balanceTop = Color(0xFF5B6EA3);
  static const Color balanceBottom = Color(0xFF3F4B72);
}
