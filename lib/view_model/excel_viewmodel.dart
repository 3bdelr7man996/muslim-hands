import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:muslims_hands/core/toast_helper.dart';
import '../models/beneficiary_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_filex/open_filex.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ExcelViewModel extends ChangeNotifier {
  List<Beneficiary> beneficiaries = [];
  String? pickedFilePath;
  bool pickFileLoad = false;
  // Function to pick Excel file and read content
  Future<void> pickExcelFile() async {
    try {
      beneficiaries = [];
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls', 'csv'],
      );

      if (result != null) {
        pickFileLoad = true;
        notifyListeners();
        File file = File(result.files.single.path!);
        pickedFilePath = result.files.single.path!;

        String fileExtension = pickedFilePath!.split('.').last.toLowerCase();

        if (fileExtension == 'xlsx' || fileExtension == 'xls') {
          await _processExcelFile(file);
        } else if (fileExtension == 'csv') {
          await _processCsvFile(file);
        }

        pickFileLoad = false;
        notifyListeners();
      }
    } catch (e) {
      debugPrint(e.toString());
      pickFileLoad = false;
      notifyListeners();
    }
  }

  Future<void> _processExcelFile(File file) async {
    try {
      var bytes = file.readAsBytesSync();
      var excel = Excel.decodeBytes(bytes);

      // Assuming the sheet name is known or using the first sheet
      var sheet = excel.sheets.values.first;

      // Skipping header (row[0])
      for (int i = 1; i < sheet.maxRows; i++) {
        List<Data?> row = sheet.row(i);
        if (row[0]?.value == null || row[2]?.value == null) {
          continue;
        }
        if (row.length >= 3) {
          beneficiaries.add(Beneficiary(
            beneficiaryName: row[0]!.value.toString(),
            beneficiaryNumber: row[1]!.value.toString(),
            unitsDisbursed: int.tryParse(row[2]!.value.toString()) ?? 0,
          ));
        }
      }
      await _saveBeneficiariesToLocal();
    } catch (e) {
      debugPrint("Error processing Excel file: $e");
    }
  }

  Future<void> _processCsvFile(File file) async {
    try {
      debugPrint("--------- Processing csv file -------");
      final input = file.openRead();
      final fields = await input
          .transform(utf8.decoder) // Decode bytes to UTF-8
          .transform(const CsvToListConverter()) // Convert CSV to List
          .toList();

      // Skipping header (fields[0])
      for (int i = 1; i < fields.length; i++) {
        String joinedField = fields[i].join(";");
        List<String> row = joinedField.split(';');
        if (row.isNotEmpty && row.length >= 3) {
          beneficiaries.add(Beneficiary(
            beneficiaryName: row[0].toString(),
            beneficiaryNumber: row[1].toString(),
            unitsDisbursed: int.tryParse(row[2].toString()) ?? 0,
          ));
        }
      }
      await _saveBeneficiariesToLocal();
    } catch (e) {
      debugPrint("Error processing CSV file: $e");
    }
  }

  //save excel in locl
  // Save beneficiaries list to local storage
  Future<void> _saveBeneficiariesToLocal() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      List<String> jsonList =
          beneficiaries.map((b) => jsonEncode(b.toJson())).toList();
      await prefs.setStringList('beneficiaries', jsonList);
      debugPrint("Beneficiaries saved to local storage");
    } catch (e) {
      debugPrint("Error saving beneficiaries: $e");
    }
  }

  // Read beneficiaries list from local storage
  Future<void> readBeneficiariesFromLocal() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      List<String>? jsonList = prefs.getStringList('beneficiaries');

      if (jsonList != null) {
        beneficiaries = jsonList
            .map((jsonString) => Beneficiary.fromJson(jsonDecode(jsonString)))
            .toList();
        notifyListeners();
        debugPrint("Beneficiaries loaded from local storage");
      }
    } catch (e) {
      debugPrint("Error reading beneficiaries: $e");
    }
  }

  Future<void> loadFromSavedExcel(File file) async {
    try {
      pickFileLoad = false;
      notifyListeners();
      beneficiaries = [];
      pickedFilePath = file.path;

      var bytes = file.readAsBytesSync();
      var excel = Excel.decodeBytes(bytes);

      // Assuming the sheet name is known or using the first sheet
      var sheet = excel.sheets.values.first;

      // Skipping header (row[0])
      for (int i = 1; i < sheet.maxRows; i++) {
        List<Data?> row = sheet.row(i);
        if (row[0]?.value == null || row[2]?.value == null) {
          continue;
        }
        if (row.length >= 3) {
          beneficiaries.add(Beneficiary(
            beneficiaryName: row[0]!.value.toString(),
            beneficiaryNumber: row[1]!.value.toString(),
            unitsDisbursed: int.tryParse(row[2]!.value.toString()) ?? 0,
            date: row[3]!.value.toString().isEmpty
                ? null
                : row[3]!.value.toString(),
          ));
        }
      }
      pickFileLoad = false;
      notifyListeners();
    } catch (e) {
      debugPrint(e.toString());
      pickFileLoad = false;
      notifyListeners();
    }
  }

  // Add current date to the clicked row
  void addDateToBeneficiary(String number) {
    String currentDate = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now());
    var index = beneficiaries.indexWhere((e) => e.beneficiaryNumber == number);
    beneficiaries[index].date = currentDate;
    notifyListeners();
  }

  bool saveFileLoad = false;
  // Save the updated data into a new Excel file
  Future<void> saveUpdatedExcel() async {
    saveFileLoad = true;
    notifyListeners();

    var excel = Excel.createExcel();
    var sheet = excel['Sheet1'];

    // Add headers (Arabic)
    sheet.appendRow([
      TextCellValue('اسم المستفيد'),
      TextCellValue('رقم المستفيد'),
      TextCellValue('عدد الأقراص'),
      TextCellValue('تاريخ'),
    ]);

    // Add data rows
    for (var beneficiary in beneficiaries) {
      sheet.appendRow(beneficiary.toExcelRow());
    }

    // Save the file with the current date and time
    var now = DateTime.now();
    String formattedDate = DateFormat('yyyy-MM-dd').format(now);
    String fileName = 'muslims-hands-$formattedDate.xlsx';

    // Save the file to external storage or documents folder
    Directory directory = await getApplicationDocumentsDirectory();
    // List<Directory>? directories =
    //     await getExternalStorageDirectories(type: StorageDirectory.documents);
    // if (directories != null && directories.isNotEmpty) {
    //   directory = directories.first;
    //   debugPrint("directory path ${directory.path}");
    // }
    String filePath = '${directory.path}/$fileName';
    File(filePath)
      ..createSync(recursive: true)
      ..writeAsBytesSync(excel.encode()!);
    // Optionally, show confirmation to user
    debugPrint('File saved: $filePath');
    ShowToastHelper.showToast(msg: "تم حفظ الملف بنجاح", isError: false);
    beneficiaries = [];
    saveFileLoad = false;
    notifyListeners();
  }

//?====================[ show and share save excel files ]======================

  List<File> savedFiles = [];
  bool isLoading = false;
  DateTime? selectedDate;

  // Fetch files from the Documents directory and filter by date
  Future<void> fetchSavedFiles({DateTime? filterDate}) async {
    try {
      isLoading = true;
      notifyListeners();

      final directory = await getApplicationDocumentsDirectory();
      final path = directory.path;

      final dir = Directory(path);
      final List<FileSystemEntity> files = dir.listSync();

      // Format the date to match file naming pattern
      String? formattedDate;
      if (filterDate != null) {
        formattedDate = DateFormat('yyyy-MM-dd').format(filterDate);
      } else {
        formattedDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
      }

      // Filter by file name and date
      ///data/user/0/com.muslims_hands.app/app_flutter/muslims-hands-20241018_1019.xlsx

      savedFiles = files
          .where((file) =>
              file is File &&
              file.path.endsWith('.xlsx') &&
              file.path.contains('muslims-hands-$formattedDate'))
          .map((file) => File(file.path))
          .toList();

      isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint(e.toString());
      isLoading = false;
      notifyListeners();
    }
  }

  // Share the file
  Future<void> shareFile(File file) async {
    await Share.shareXFiles([XFile(file.path)]);
  }

  // Open the file as a document
  Future<void> openFile(File file) async {
    await OpenFilex.open(file.path);
  }

  // Update the selected date
  void updateSelectedDate(DateTime? date) {
    selectedDate = date;
    notifyListeners();
  }

  //?==========================[ qr code scan ]=================================
  Barcode? barcode;
  Beneficiary? matchBeneficiary;
  void initSearch() {
    barcode = null;
    matchBeneficiary = null;
    notifyListeners();
  }

  void handleBarcode(BarcodeCapture barcodes) {
    barcode = barcodes.barcodes.firstOrNull;
    if (barcode != null) {
      // print("brcode valueeee=${barcode?.displayValue}");
      for (int i = 0; i < beneficiaries.length; i++) {
        if (beneficiaries[i].beneficiaryNumber == barcode?.displayValue) {
          if (beneficiaries[i].date == null) {
            matchBeneficiary = beneficiaries[i];
            notifyListeners();
            return;
          } else {
            String fdate = DateFormat('yyyy-MM-dd').format(DateTime.now());
            if (beneficiaries[i].date!.contains(fdate)) {
              // ShowToastHelper.showToast(
              //     msg: "تم صرف معونة اليوم بالفعل !", isError: true);
              beneficiaries[i].isRecieved = true;
              matchBeneficiary = beneficiaries[i];
              notifyListeners();
              return;
            } else {
              matchBeneficiary = beneficiaries[i];
              notifyListeners();
              return;
            }
          }
        }
      }
      ShowToastHelper.showToast(msg: "لا يوجد هذا الباركود", isError: true);
    }
  }
}
