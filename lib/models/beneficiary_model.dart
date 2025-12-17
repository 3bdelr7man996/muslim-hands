import 'package:excel/excel.dart';

class Beneficiary {
  String beneficiaryName;
  String beneficiaryNumber;
  int unitsDisbursed;
  bool isRecieved;
  String? date; // Will be added when the row is clicked

  Beneficiary({
    required this.beneficiaryName,
    required this.beneficiaryNumber,
    required this.unitsDisbursed,
    this.date,
    this.isRecieved = false,
  });

  // Convert the model to a list for Excel saving
  List<TextCellValue> toExcelRow() {
    return [
      TextCellValue(beneficiaryName),
      TextCellValue(beneficiaryNumber),
      TextCellValue(unitsDisbursed.toString()),
      TextCellValue(date ?? '')
    ];
  }

  Map<String, dynamic> toJson() {
    return {
      'beneficiaryName': beneficiaryName,
      'beneficiaryNumber': beneficiaryNumber,
      'unitsDisbursed': unitsDisbursed,
    };
  }

  // Convert JSON to Beneficiary
  factory Beneficiary.fromJson(Map<String, dynamic> json) {
    return Beneficiary(
      beneficiaryName: json['beneficiaryName'],
      beneficiaryNumber: json['beneficiaryNumber'],
      unitsDisbursed: json['unitsDisbursed'],
    );
  }
}
