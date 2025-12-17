import 'package:flutter/material.dart';
import 'package:muslims_hands/core/app_colors.dart';
import 'package:muslims_hands/view/excel_picker_screen.dart';
import 'package:muslims_hands/view_model/excel_viewmodel.dart';
import 'package:provider/provider.dart';

// import 'package:intl/intl.dart' as intl;

class SavedFilesScreen extends StatefulWidget {
  const SavedFilesScreen({super.key});

  @override
  State<SavedFilesScreen> createState() => _SavedFilesScreenState();
}

class _SavedFilesScreenState extends State<SavedFilesScreen> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ExcelViewModel>(context, listen: false)
          .fetchSavedFiles(filterDate: null);
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final savedFilesViewModel = Provider.of<ExcelViewModel>(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الملفات التي حفظها'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // ElevatedButton(
              //   onPressed: () async {
              //     // Open date picker
              //     DateTime? selectedDate = await showDatePicker(
              //       context: context,
              //       initialDate:
              //           savedFilesViewModel.selectedDate ?? DateTime.now(),
              //       firstDate: DateTime(2000),
              //       lastDate: DateTime(2100),
              //     );

              //     if (selectedDate != null) {
              //       savedFilesViewModel.updateSelectedDate(selectedDate);
              //       await savedFilesViewModel.fetchSavedFiles(
              //           filterDate: null);
              //     }
              //   },
              //   child: const Text('فلتر حسب التاريخ'),
              // ),

              const SizedBox(height: 16),
              if (savedFilesViewModel.isLoading)
                Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                  ),
                )
              else if (savedFilesViewModel.savedFiles.isNotEmpty)
                Expanded(
                  child: ListView.builder(
                    itemCount: savedFilesViewModel.savedFiles.length,
                    itemBuilder: (context, index) {
                      final file = savedFilesViewModel.savedFiles[index];
                      return Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(
                              color: Colors.blueGrey, width: 2),
                        ),
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: ListTile(
                          leading: const Icon(Icons.insert_drive_file,
                              color: Colors.blue),
                          title: Text(
                            file.path.split('/').last,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          // subtitle: Text(
                          //   'اخر تعديل: ${intl.DateFormat.yMMMd().format(file.lastModifiedSync())}',
                          // ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.share,
                                    color: Colors.green),
                                onPressed: () {
                                  savedFilesViewModel.shareFile(file);
                                },
                              ),
                              // IconButton(
                              //   icon: const Icon(Icons.open_in_new,
                              //       color: Colors.blue),
                              //   onPressed: () {
                              //     savedFilesViewModel.openFile(file);
                              //   },
                              // ),

                              IconButton(
                                icon: const Icon(Icons.edit_outlined,
                                    color: Colors.cyanAccent),
                                onPressed: () {
                                  savedFilesViewModel.loadFromSavedExcel(file);
                                  Navigator.pushAndRemoveUntil(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const ExcelPickerScreen(),
                                      ),
                                      (v) => false);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                )
              else
                const Center(
                  child: Text('لا يوجد ملفات محفوظة'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
