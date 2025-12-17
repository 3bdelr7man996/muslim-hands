import 'package:flutter/material.dart';
import 'package:muslims_hands/view_model/late_payment_provider.dart';
import 'package:muslims_hands/view_model/report_provider.dart';
import 'package:provider/provider.dart';
import 'package:bot_toast/bot_toast.dart';

import 'core/app_themes.dart';
import 'view/splash_screen.dart';
import 'view_model/excel_viewmodel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MultiProvider(providers: [
    ChangeNotifierProvider(create: (_) => ExcelViewModel()),
    ChangeNotifierProvider(create: (_) => ReportProvider()),
    ChangeNotifierProvider(create: (_) => LatePaymentProvider()),
  ], child: const MainApp()));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        builder: BotToastInit(),
        theme: appTheme(),
        home: const SplashScreen(),
      ),
    );
  }
}
