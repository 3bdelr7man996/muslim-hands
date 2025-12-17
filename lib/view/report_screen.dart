import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:muslims_hands/core/toast_helper.dart';
import 'package:muslims_hands/view_model/report_provider.dart';
import 'package:provider/provider.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fromDateController = TextEditingController();
  final _toDateController = TextEditingController();
  DateTime? fromDate;
  DateTime? toDate;
  @override
  void initState() {
    context.read<ReportProvider>().clearFile();
    super.initState();
  }

  @override
  void dispose() {
    _fromDateController.dispose();
    _toDateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(
      BuildContext context, TextEditingController controller) async {
    DateTime initialDate = DateTime.now();
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      controller.text = intl.DateFormat('yyyy-MM-dd').format(pickedDate);
    }
  }

  void _onSearch(BuildContext context) {
    if (_formKey.currentState?.validate() ?? false) {
      fromDate = DateTime.parse(_fromDateController.text);
      toDate = DateTime.parse(_toDateController.text);

      if (fromDate != null && toDate != null && fromDate!.isBefore(toDate!)) {
        final reportProvider =
            Provider.of<ReportProvider>(context, listen: false);
        reportProvider.generateReport(fromDate!, toDate!);
      } else {
        ShowToastHelper.showToast(
            msg: "المدة المحددة غير صالحة", isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reportProvider = Provider.of<ReportProvider>(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text("الارشيف")),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _fromDateController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'من تاريخ',
                    hintText: 'حدد التارريخ',
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  onTap: () => _pickDate(context, _fromDateController),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'من فضلك حدد التاريخ';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _toDateController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'الى تاريخ',
                    hintText: 'حدد التاريخ',
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  onTap: () => _pickDate(context, _toDateController),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'من فضلك حدد التاريخ';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => _onSearch(context),
                  child: const Text('بحث'),
                ),
                const SizedBox(height: 20),
                if (reportProvider.isLoading)
                  const CircularProgressIndicator()
                else if (reportProvider.mergedFile != null)
                  Column(
                    children: [
                      Image.asset(
                        "assets/imgs/xlsx.png",
                        width: 50,
                        height: 60,
                      ),
                      Text(reportProvider.mergedFile!.path.split('/').last),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () => reportProvider.shareReport(),
                        child: const Text("فتح ومشاركة الملف"),
                      ),
                    ],
                  )
                else
                  const Text(
                    "لا يوجد نتائج",
                    style: TextStyle(color: Colors.grey),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
