import 'package:flutter/material.dart';
import 'package:muslims_hands/core/app_colors.dart';

import 'excel_picker_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Future<void> initConfigData() async {
    await Future.wait([
      Future.delayed(const Duration(seconds: 3)),
    ]);
    //  WidgetsFlutterBinding.ensureInitialized()
    //     .addPostFrameCallback((_) => getTrackingPermission());
  }

  @override
  void initState() {
    initConfigData().then((value) {
      Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const ExcelPickerScreen(),
          ), (v) {
        return false;
      });
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          color: const Color(0xffF7F7F7),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                "assets/imgs/muslim_hands_logo.jpg",
                width: MediaQuery.of(context).size.width / 2,
                height: MediaQuery.of(context).size.width / 2,
                fit: BoxFit.fill,
              ),
              const SizedBox(
                height: 15.0,
              ),
              CircularProgressIndicator(
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
