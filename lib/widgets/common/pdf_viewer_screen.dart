import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../config/colors.dart';

class PdfViewerScreen extends StatelessWidget {
  final pw.Document pdf;
  final String filename;

  const PdfViewerScreen({
    super.key,
    required this.pdf,
    required this.filename,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(filename, style: const TextStyle(fontSize: 16)),
        backgroundColor: AppColors.black,
        foregroundColor: Colors.white,
      ),
      body: PdfPreview(
        build: (format) => pdf.save(),
        pdfFileName: filename,
        allowPrinting: true,
        allowSharing: true,
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
        // The PdfPreview widget already includes share and download buttons
        // that use the share sheet.
      ),
    );
  }
}
