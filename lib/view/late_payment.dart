import 'package:flutter/material.dart';
import 'package:muslims_hands/core/app_colors.dart';
import 'package:muslims_hands/view_model/late_payment_provider.dart';
import 'package:provider/provider.dart';

class LatePaymentScreen extends StatelessWidget {
  const LatePaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LatePaymentProvider>(context, listen: false);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('المستبدلين من الصرف'),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              child: Column(
                children: [
                  _buildTextFormField(
                    controller: provider.beneficiaryNameController,
                    label: 'اسم المستفيد',
                  ),
                  _buildTextFormField(
                    controller: provider.beneficiaryNumberController,
                    label: 'رقم المستفيد',
                    keyboardType: TextInputType.number,
                  ),
                  _buildTextFormField(
                    controller: provider.tabletsController,
                    label: 'عدد الأقراص',
                    keyboardType: TextInputType.number,
                  ),
                  _buildTextFormField(
                    controller: provider.dateController,
                    label: 'تاريخ',
                    hintText: 'YYYY-MM-DD',
                  ),
                  _buildTextFormField(
                    controller: provider.pointNameController,
                    label: 'اسم النقطة',
                    //hintText: 'YYYY-MM-DD',
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => provider.saveDataToExcel(context),
                    child: const Text('حفظ '),
                  ),
                  // const SizedBox(height: 10),
                  // ElevatedButton(
                  //   onPressed: () => provider.showSavedFile(context),
                  //   child: const Text('عرض الملف المحفوظ'),
                  // ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () => provider.shareExcelFile(context),
                    child: const Text(' مشاركة الملف'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    TextInputType keyboardType = TextInputType.text,
    String? hintText,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          hintText: hintText,
          labelStyle: TextStyle(color: AppColors.secondary),
          border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(16.0))),
        ),
        keyboardType: keyboardType,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter $label';
          }
          return null;
        },
      ),
    );
  }
}
