import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/letterhead_data.dart';

class PdfService {
  // Now returns Future<Uint8List> instead of void
  static Future<Uint8List> generateLetterheadBytes(LetterheadData data) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(16),
        build: (pw.Context context) {
          return pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.black, width: 1.5),
            ),
            padding: const pw.EdgeInsets.all(24),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(
                  child: pw.Text(
                    'OFFICIAL LETTERHEAD HEADING',
                    style: pw.TextStyle(
                        fontSize: 22, fontWeight: pw.FontWeight.bold),
                  ),
                ),
                pw.SizedBox(height: 30),
                pw.Text('Name: ${data.studentName}',
                    style: const pw.TextStyle(fontSize: 14)),
                pw.SizedBox(height: 8),
                pw.Text('Roll No: ${data.rollNo}',
                    style: const pw.TextStyle(fontSize: 14)),
                pw.SizedBox(height: 20),
                pw.TableHelper.fromTextArray(
                  context: context,
                  cellAlignment: pw.Alignment.centerLeft,
                  headerDecoration:
                      const pw.BoxDecoration(color: PdfColors.grey300),
                  headerHeight: 30,
                  cellHeight: 30,
                  columnWidths: {
                    for (int i = 0; i < data.headers.length; i++)
                      i: const pw.IntrinsicColumnWidth(),
                  },
                  headers: data.headers,
                  data: data.rows,
                ),
                pw.Spacer(),
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('To,',
                            style:
                                pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Text('The Director / Principal,'),
                        pw.Text('Department of Technology,'),
                        pw.Text('Administration Block.'),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
                      children: [
                        pw.SizedBox(height: 40),
                        pw.Text('_______________________'),
                        pw.SizedBox(height: 4),
                        pw.Text('Authorized Signatory',
                            style:
                                pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Text('Dr. Smith Sharma'),
                        pw.Text('Head of Operations'),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    // Return the raw bytes of the generated PDF
    return pdf.save();
  }
}
