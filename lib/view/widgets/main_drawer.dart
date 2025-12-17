import 'package:flutter/material.dart';
import 'package:muslims_hands/core/app_colors.dart';
import 'package:muslims_hands/view/late_payment.dart';
import 'package:muslims_hands/view/report_screen.dart';
import 'package:muslims_hands/view/saved_files_screen.dart';

class MainDrawer extends StatelessWidget {
  const MainDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Drawer Header
          DrawerHeader(
            decoration: BoxDecoration(
              color: AppColors.primary,
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.account_circle,
                  size: 80,
                  color: Colors.white,
                ),
                SizedBox(height: 8),
                Text(
                  'مرحبا بك',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          // Home Tile
          ListTile(
              leading: const Icon(Icons.person_pin_outlined),
              title: const Text('البطاقات المصروفة اليوم'),
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SavedFilesScreen(),
                    ));
              }),
          // Archive Tile
          ListTile(
            leading: const Icon(Icons.archive),
            title: const Text('الارشيف'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ReportScreen(),
                ),
              );
            },
          ),
          // Logout Tile
          ListTile(
            leading: const Icon(Icons.edit_document),
            title: const Text('المستبدلين من الصرف'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LatePaymentScreen(),
                ),
              );
              // Add your logout logic here
            },
          ),
        ],
      ),
    );
  }
}
