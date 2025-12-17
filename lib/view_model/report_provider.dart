import 'dart:io';

import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:muslims_hands/core/toast_helper.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ReportProvider with ChangeNotifier {
  bool isLoading = false;
  File? mergedFile;

  void clearFile() {
    mergedFile = null;
  }

  Future<void> generateReport(DateTime fromDate, DateTime toDate) async {
    isLoading = true;
    notifyListeners();

    mergedFile = await mergeExcelFiles(fromDate, toDate);

    isLoading = false;
    notifyListeners();
  }

  void shareReport() {
    if (mergedFile != null) {
      openOrShareFile(mergedFile!);
    }
  }

  Future<List<File>> _fetchExcelFilesInRange(
      DateTime fromDate, DateTime toDate) async {
    Directory directory = await getApplicationDocumentsDirectory();
    List<File> filteredFiles = [];

    // Get all files in the directory
    List<FileSystemEntity> files = directory.listSync();

    for (var file in files) {
      if (file is File && file.path.endsWith('.xlsx')) {
        // Extract date from filename (e.g., 'muslims-hands-2024-11-16.xlsx')
        final fileName = file.path.split('/').last;
        final datePattern = RegExp(r'muslims-hands-(\d{4}-\d{2}-\d{2})\.xlsx');
        final match = datePattern.firstMatch(fileName);

        if (match != null) {
          final fileDate = DateTime.parse(match.group(1)!);

          // Check if the file date falls within the specified range
          if (fileDate.isAfter(fromDate.subtract(const Duration(days: 1))) &&
              fileDate.isBefore(toDate.add(const Duration(days: 1)))) {
            filteredFiles.add(file);
          }
        }
      }
    }

    return filteredFiles;
  }

  Future<File?> mergeExcelFiles(DateTime fromDate, DateTime toDate) async {
    List<File> filesToMerge = await _fetchExcelFilesInRange(fromDate, toDate);

    if (filesToMerge.isEmpty) {
      ShowToastHelper.showToast(
          msg: "لا يوجد ملفات في الفترة المحددة", isError: true);
      return null;
    }

    var mergedExcel = Excel.createExcel();
    var mergedSheet = mergedExcel['Sheet1'];

    // Add headers
    mergedSheet.appendRow([
      TextCellValue('اسم المستفيد'),
      TextCellValue('رقم المستفيد'),
      TextCellValue('عدد الأقراص'),
      TextCellValue('تاريخ'),
    ]);

    // Loop through files and merge content
    for (var file in filesToMerge) {
      var bytes = await file.readAsBytes();
      var excel = Excel.decodeBytes(bytes);
      var sheet = excel['Sheet1'];

      // Skip header row and append remaining rows
      for (var i = 1; i < sheet.rows.length; i++) {
        mergedSheet.appendRow(sheet.rows[i].map((v) => v!.value).toList());
      }
    }

    // Save merged file
    Directory directory = await getApplicationDocumentsDirectory();
    String formattedDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
    String mergedFileName = 'mh-report-$formattedDate.xlsx';
    String filePath = '${directory.path}/$mergedFileName';

    File mergedFile = File(filePath)
      ..createSync(recursive: true)
      ..writeAsBytesSync(mergedExcel.encode()!);

    ShowToastHelper.showToast(
      msg: "تم انشاء وحفظ الملف بنجاح",
      isError: false,
    );
    return mergedFile;
  }

  Future<void> openOrShareFile(File file) async {
    if (await file.exists()) {
      Share.shareXFiles([XFile(file.path)], text: 'تحقق من تقرير Excel المدمج');
    } else {
      ShowToastHelper.showToast(msg: "الملف غير موجود", isError: true);
    }
  }
}
