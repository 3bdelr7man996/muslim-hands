import 'dart:io';
import 'package:flutter/material.dart';
import 'package:excel/excel.dart';
import 'package:muslims_hands/core/toast_helper.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

class LatePaymentProvider extends ChangeNotifier {
  final TextEditingController beneficiaryNameController =
      TextEditingController();
  final TextEditingController beneficiaryNumberController =
      TextEditingController();
  final TextEditingController tabletsController = TextEditingController();
  final TextEditingController pointNameController = TextEditingController();

  final TextEditingController dateController = TextEditingController(
    text: DateTime.now().toString(),
  );

  String _fileName = '';

  LatePaymentProvider() {
    _fileName = _generateFileName();
    _initializeDate();
  }
  void _initializeDate() {
    final currentDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
    dateController.text = currentDate;
  }

  String _generateFileName() {
    final currentDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
    return 'late_payment_mh_$currentDate.xlsx';
  }

  Future<String> _getFilePath() async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/$_fileName';
  }

  Future<void> saveDataToExcel(BuildContext context) async {
    if (_isFormValid()) {
      final filePath = await _getFilePath();
      final beneficiaryName = beneficiaryNameController.text;
      final beneficiaryNumber = beneficiaryNumberController.text;
      final tablets = tabletsController.text;
      final date = dateController.text;
      final pointName = pointNameController.text;

      var excel = Excel.createExcel();
      var sheet = excel['Late Payments'];

      File file = File(filePath);
      if (file.existsSync()) {
        var bytes = file.readAsBytesSync();
        excel = Excel.decodeBytes(bytes);
        sheet = excel['Late Payments'];
        excel.setDefaultSheet('Late Payments');
      } else {
        sheet.appendRow([
          TextCellValue('اسم المستفيد'),
          TextCellValue('رقم المستفيد'),
          TextCellValue('عدد الأقراص'),
          TextCellValue('تاريخ'),
          TextCellValue('اسم النقطة'),
        ]);
      }

      sheet.appendRow([
        TextCellValue(beneficiaryName),
        TextCellValue(beneficiaryNumber),
        TextCellValue(tablets),
        TextCellValue(date),
        TextCellValue(pointName),
      ]);

      final excelData = excel.encode();
      if (excelData != null) {
        file.writeAsBytesSync(excelData);
        notifyListeners();
        ShowToastHelper.showToast(msg: 'تم حفظ البيانات بنجاح', isError: false);
        clearForms();
      }
    } else {
      ShowToastHelper.showToast(
        msg: 'قم بادخال جميع البيانات',
        isError: true,
      );
    }
  }

  Future<void> shareExcelFile(BuildContext context) async {
    final filePath = await _getFilePath();
    File file = File(filePath);
    if (file.existsSync()) {
      await Share.shareXFiles([XFile(filePath)],
          text: 'ملف المتخلفين عن الدفع');
    } else {
      ShowToastHelper.showToast(msg: 'لا يوجد ملفات', isError: false);
    }
  }

  Future<void> showSavedFile(BuildContext context) async {
    final filePath = await _getFilePath();
    File file = File(filePath);
    if (file.existsSync()) {
      ShowToastHelper.showToast(
        msg: 'تم ايجاد هذا الملف $_fileName',
        isError: false,
      );
    } else {
      ShowToastHelper.showToast(msg: 'لم يتم حفظ ملفات اليوم', isError: false);
    }
  }

  bool _isFormValid() {
    return beneficiaryNameController.text.isNotEmpty &&
        beneficiaryNumberController.text.isNotEmpty &&
        tabletsController.text.isNotEmpty &&
        dateController.text.isNotEmpty &&
        pointNameController.text.isNotEmpty;
  }

  void disposeControllers() {
    beneficiaryNameController.dispose();
    beneficiaryNumberController.dispose();
    tabletsController.dispose();
    dateController.dispose();
    pointNameController.dispose();
  }

  void clearForms() {
    beneficiaryNameController.clear();
    beneficiaryNumberController.clear();
    tabletsController.clear();
    pointNameController.clear();
    _initializeDate();
  }
}
