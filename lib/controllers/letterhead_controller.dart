import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/letterhead_data.dart';
import '../services/pdf_service.dart';

class LetterheadController extends GetxController {
  final nameController = TextEditingController();
  final rollNoController = TextEditingController();

  final RxString studentName = ''.obs;
  final RxString rollNo = ''.obs;

  // We initialize with your standard default headers
  final RxList<String> headers =
      ['S.no', 'Name', 'Particulars', 'Nomenclature', 'Remarks'].obs;
  final RxList<List<String>> rows = <List<String>>[].obs;

  @override
  void onInit() {
    super.onInit();
    nameController.addListener(() => studentName.value = nameController.text);
    rollNoController.addListener(() => rollNo.value = rollNoController.text);
  }

  @override
  void onClose() {
    nameController.dispose();
    rollNoController.dispose();
    super.onClose();
  }

  // --- UPDATED DIALOG LOGIC ---
  void showColumnsDialog() {
    // 1. Create a temporary list to hold changes before the user clicks "Save"
    final RxList<String> tempHeaders = List<String>.from(headers).obs;
    final TextEditingController newColController = TextEditingController();

    Get.defaultDialog(
      title: 'Customize Table Columns',
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Current Columns (Tap X to remove):',
                style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 8),

            // 2. Interactive Chips for existing columns
            Obx(() => Wrap(
                  spacing: 8.0,
                  runSpacing: 4.0,
                  children: tempHeaders.asMap().entries.map((entry) {
                    final int index = entry.key;
                    final String header = entry.value;
                    return Chip(
                      label: Text(header),
                      deleteIcon: const Icon(Icons.cancel, size: 18),
                      onDeleted: () =>
                          tempHeaders.removeAt(index), // Removes the column
                    );
                  }).toList(),
                )),

            const Divider(height: 24),
            const Text('Add New Column:',
                style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 8),

            // 3. Input to add custom columns
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: newColController,
                    decoration: const InputDecoration(
                      hintText: 'e.g., Date, Signature',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    if (newColController.text.trim().isNotEmpty) {
                      tempHeaders.add(newColController.text.trim());
                      newColController.clear();
                    }
                  },
                  child: const Text('Add'),
                ),
              ],
            ),

            const SizedBox(height: 16),
            // Optional: A quick way to get the original standard headers back
            Center(
              child: TextButton.icon(
                onPressed: () {
                  tempHeaders.value = [
                    'S.no',
                    'Name',
                    'Particulars',
                    'Nomenclature',
                    'Remarks'
                  ];
                },
                icon: const Icon(Icons.restore, size: 16),
                label: const Text('Reset to Standard Defaults'),
              ),
            )
          ],
        ),
      ),
      textConfirm: 'Save Changes',
      textCancel: 'Cancel',
      onConfirm: () {
        if (tempHeaders.isNotEmpty) {
          headers.value = tempHeaders;
          rows.clear(); // Clear rows because the table structure changed
        } else {
          Get.snackbar('Error', 'You must have at least one column.');
          return;
        }
        Get.back(); // Close dialog
      },
    );
  }

  void showAddRowDialog() {
    if (headers.isEmpty) return;
    List<TextEditingController> rowControllers =
        List.generate(headers.length, (index) => TextEditingController());

    Get.defaultDialog(
      title: 'Add New Row',
      content: SizedBox(
        width: 300,
        height: 300,
        child: SingleChildScrollView(
          child: Column(
            children: List.generate(headers.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: TextField(
                  controller: rowControllers[index],
                  decoration: InputDecoration(
                      labelText: headers[index],
                      border: const OutlineInputBorder()),
                ),
              );
            }),
          ),
        ),
      ),
      textConfirm: 'Add Row',
      textCancel: 'Cancel',
      onConfirm: () {
        final newRow = rowControllers.map((c) => c.text).toList();
        rows.add(newRow);
        Get.back();
      },
    );
  }

  void removeRow(int index) {
    rows.removeAt(index);
  }

  Future<Uint8List> generatePdfBytes() async {
    final documentData = LetterheadData(
      studentName: studentName.value.isEmpty ? '...' : studentName.value,
      rollNo: rollNo.value.isEmpty ? '...' : rollNo.value,
      headers: headers.toList(),
      rows: rows.toList(),
    );

    return await PdfService.generateLetterheadBytes(documentData);
  }
}
