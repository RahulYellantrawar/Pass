import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import '../controllers/letterhead_controller.dart';

class FormScreen extends StatelessWidget {
  const FormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LetterheadController());

    // LayoutBuilder automatically detects screen resizing
    return LayoutBuilder(
      builder: (context, constraints) {
        // We define a breakpoint of 800 pixels width
        final isDesktop = constraints.maxWidth > 800;

        if (isDesktop) {
          // --- DESKTOP / WIDE WEB LAYOUT ---
          return Scaffold(
            appBar: AppBar(title: const Text('Live PDF Letterhead Generator')),
            body: Row(
              children: [
                Expanded(
                    flex: 1,
                    child: _buildFormContent(controller, isDesktop: true)),
                const VerticalDivider(width: 1, thickness: 1),
                Expanded(flex: 1, child: _buildPdfPreview(controller)),
              ],
            ),
          );
        } else {
          // --- MOBILE / NARROW WEB LAYOUT ---
          return DefaultTabController(
            length: 2,
            child: Scaffold(
              appBar: AppBar(
                title: const Text('Letterhead Generator'),
                bottom: const TabBar(
                  tabs: [
                    Tab(icon: Icon(Icons.edit_document), text: 'Data Entry'),
                    Tab(icon: Icon(Icons.picture_as_pdf), text: 'Preview PDF'),
                  ],
                ),
              ),
              body: TabBarView(
                children: [
                  _buildFormContent(controller, isDesktop: false),
                  _buildPdfPreview(controller),
                ],
              ),
            ),
          );
        }
      },
    );
  }

  // Extracted Form UI so we don't duplicate code for Desktop and Mobile
  Widget _buildFormContent(LetterheadController controller,
      {required bool isDesktop}) {
    return Padding(
      padding: EdgeInsets.all(isDesktop ? 24.0 : 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller.nameController,
                  decoration: const InputDecoration(
                      labelText: 'Student Name', border: OutlineInputBorder()),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: controller.rollNoController,
                  decoration: const InputDecoration(
                      labelText: 'Roll No.', border: OutlineInputBorder()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 1. Wrap the text in an Expanded widget
              Expanded(
                child: Obx(() => Text(
                      'Columns: ${controller.headers.join(', ')}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      overflow: TextOverflow
                          .ellipsis, // This will now work correctly!
                    )),
              ),

              // 2. Add a tiny bit of spacing so the '...' doesn't touch the settings icon
              const SizedBox(width: 8),

              // 3. The buttons remain exactly the same
              Row(
                mainAxisSize:
                    MainAxisSize.min, // Good practice to keep nested rows tight
                children: [
                  IconButton(
                    onPressed: controller.showColumnsDialog,
                    icon: const Icon(Icons.settings, color: Colors.indigo),
                    tooltip: 'Edit Columns',
                  ),
                  ElevatedButton.icon(
                    onPressed: controller.showAddRowDialog,
                    icon: const Icon(Icons.add),
                    label: const Text('Row'),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 32),
          Expanded(
            child: Obx(() {
              if (controller.rows.isEmpty) {
                return const Center(
                    child: Text('Add a row to see it in the table.'));
              }
              return ListView.builder(
                itemCount: controller.rows.length,
                itemBuilder: (context, index) {
                  final rowData = controller.rows[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8.0),
                    child: ListTile(
                      leading: CircleAvatar(child: Text('${index + 1}')),
                      title: Text(rowData.join(' | '),
                          maxLines: 2, overflow: TextOverflow.ellipsis),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => controller.removeRow(index),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  // Extracted PDF Preview UI
  Widget _buildPdfPreview(LetterheadController controller) {
    return Container(
      color: Colors.grey[200],
      child: Obx(() {
        // Registering dependencies for GetX Obx
        final _ = controller.studentName.value;
        final __ = controller.rollNo.value;
        final ___ = controller.headers.length;
        final ____ = controller.rows.length;

        return PdfPreview(
          build: (format) => controller.generatePdfBytes(),
          allowSharing: true,
          allowPrinting: true,
          canChangeOrientation:
              false, // Prevents users from accidentally messing up the landscape layout
          canChangePageFormat: false,
          initialPageFormat: PdfPageFormat.a4.landscape,
          pdfFileName: 'Letterhead_${controller.rollNo.value}.pdf',
        );
      }),
    );
  }
}
