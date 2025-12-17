import 'package:flutter/material.dart';
import 'package:muslims_hands/core/app_colors.dart';
import 'package:muslims_hands/models/beneficiary_model.dart';
import 'package:muslims_hands/view_model/excel_viewmodel.dart';
import 'package:provider/provider.dart';

import 'qr_code_scaneer.dart';
import 'saved_files_screen.dart';
import 'widgets/main_drawer.dart';

class ExcelPickerScreen extends StatefulWidget {
  const ExcelPickerScreen({super.key});

  @override
  State<ExcelPickerScreen> createState() => _ExcelPickerScreenState();
}

class _ExcelPickerScreenState extends State<ExcelPickerScreen> {
  @override
  void initState() {
    context.read<ExcelViewModel>().readBeneficiariesFromLocal();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final excelViewModel = Provider.of<ExcelViewModel>(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: const MainDrawer(),
        appBar: AppBar(
          title: const Text('عرض وتعديل ملف الاكسيل'),
          //automaticallyImplyLeading: false,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: ElevatedButton(
                      onPressed: () async {
                        await excelViewModel.pickExcelFile();
                      },
                      child: const Text('حدد ملف الاكسيل'),
                    ),
                  ),
                  const SizedBox(width: 15.0),
                  Flexible(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SavedFilesScreen(),
                            ));
                      },
                      child: const Text(
                        'عرض الملفات المحفوظة ',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Display the Excel data in a styled table
              Expanded(
                child: excelViewModel.pickFileLoad
                    ? Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : excelViewModel.beneficiaries.isNotEmpty
                        ? SingleChildScrollView(
                            scrollDirection: Axis.vertical,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: DataTable(
                                headingRowColor: WidgetStateColor.resolveWith(
                                  (states) => Colors.blueGrey.shade100,
                                ),
                                border: TableBorder.all(
                                  color: Colors.blueGrey,
                                  style: BorderStyle.solid,
                                  width: 2,
                                ),
                                columns: [
                                  DataColumn(
                                    label: Text(
                                      'اسم المستفيد',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.secondary),
                                    ),
                                  ),
                                  DataColumn(
                                    label: Text(
                                      'رقم المستفيد',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.secondary),
                                    ),
                                  ),
                                  DataColumn(
                                    label: Text(
                                      'عدد الأقراص',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.secondary),
                                    ),
                                  ),
                                  DataColumn(
                                    label: Text(
                                      'تاريخ',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.secondary),
                                    ),
                                  ),
                                ],
                                rows: excelViewModel.beneficiaries
                                    .map((beneficiary) {
                                  return DataRow(
                                    cells: [
                                      DataCell(
                                          Text(beneficiary.beneficiaryName)),
                                      DataCell(
                                          Text(beneficiary.beneficiaryNumber)),
                                      DataCell(Text(
                                          "${beneficiary.unitsDisbursed}")),
                                      DataCell(
                                        InkWell(
                                          onTap: () {
                                            // String formattedDate =
                                            //     intl.DateFormat(
                                            //             'dd/MM/yyyy hh:mm')
                                            //         .format(DateTime.now());
                                            // if (beneficiary.date == null) {
                                            //   showAdaptiveDialog(
                                            //     context: context,
                                            //     builder: (context) =>
                                            //         ConfirmDialog(
                                            //       formattedDate: formattedDate,
                                            //       beneficiary: beneficiary,
                                            //       excelViewModel:
                                            //           excelViewModel,
                                            //     ),
                                            //   );
                                            // }
                                          },
                                          child: beneficiary.date != null
                                              ? Text(beneficiary.date!)
                                              : const Text(
                                                  'امسح ال Qr Code',
                                                  style: TextStyle(
                                                      color: Colors.redAccent),
                                                ),
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                          )
                        : const Center(
                            child: Text(
                              'لايوجد بيانات متاحة \nمن فضلك اختار ملف الاكسيل ',
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
              ),
              const SizedBox(height: 16),
              Consumer<ExcelViewModel>(
                builder: (context, provider, child) {
                  if (provider.saveFileLoad) {
                    return const CircularProgressIndicator();
                  } else {
                    return provider.beneficiaries.isNotEmpty
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              ElevatedButton(
                                onPressed: () {
                                  excelViewModel.saveUpdatedExcel();
                                },
                                child: const Text("حفظ"),
                              ),
                              ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const BarcodeScanner(),
                                        ));
                                  },
                                  child: const Text("QR Code")),
                            ],
                          )
                        : const SizedBox.shrink();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    super.key,
    required this.formattedDate,
    required this.excelViewModel,
    required this.beneficiary,
  });
  final String formattedDate;
  final ExcelViewModel excelViewModel;
  final Beneficiary beneficiary;
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl, // Set RTL direction
      child: AlertDialog(
        title: const Text('تأكيد التسليم'),
        content: Text('تأكيد التسليم بتاريخ $formattedDate'),
        actions: <Widget>[
          TextButton(
            child: const Text('الغاء'),
            onPressed: () {
              Navigator.of(context).pop(); // Close the dialog
            },
          ),
          TextButton(
            child: const Text('تأكيد'),
            onPressed: () {
              // Confirm the date addition
              excelViewModel
                  .addDateToBeneficiary(beneficiary.beneficiaryNumber);

              Navigator.of(context).pop(); // Close the dialog after confirming
            },
          ),
        ],
      ),
    );
  }
}
