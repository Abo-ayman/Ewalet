import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_colors.dart';
import 'data/sample_data.dart';
import 'screens/main_shell.dart';
import 'state/wallet_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // استعادة الأرصدة والحوالات المحفوظة قبل إنشاء واجهة التطبيق.
  final store = await WalletStore.load(
    initialBalances: sampleBalances,
    initialTransfers: buildSampleTransfers(),
  );

  // WalletScope فوق MaterialApp حتى تصل البيانات لكل الشاشات والنوافذ.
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
        fontFamily: 'Tajawal',
        textTheme: const TextTheme(
          bodyLarge: TextStyle(fontSize: 16),
          bodyMedium: TextStyle(fontSize: 16),
          bodySmall: TextStyle(fontSize: 14),
          titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          titleSmall: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          labelLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      home: const MainShell(),
    );
  }
}
