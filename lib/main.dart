import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_colors.dart';
import 'data/sample_data.dart';
import 'screens/main_shell.dart';
import 'state/wallet_store.dart';

void main() {
  // مخزن واحد لكل التطبيق — يحمل الأرصدة والحوالات
  final store = WalletStore(
    initialBalances: sampleBalances,
    initialTransfers: buildSampleTransfers(),
  );

  // WalletScope فوق MaterialApp حتى تصل البيانات لكل الشاشات والنوافذ
  runApp(WalletScope(store: store, child: const WalletApp()));
}

class WalletApp extends StatelessWidget {
  const WalletApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'المحفظة',

      // العربية + الاتجاه من اليمين لليسار لكل التطبيق
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
        ),
        // fontFamily: 'Alexandria', // فعّلها بعد إضافة الخط في pubspec.yaml
      ),
      home: const MainShell(),
    );
  }
}
