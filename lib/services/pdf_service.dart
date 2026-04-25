import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/salary_model.dart';
import '../models/bill_model.dart';
import '../models/qc_model.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import '../widgets/common/pdf_viewer_screen.dart';

class PdfService {
  static Future<void> generateSalarySlip(BuildContext context, SalaryModel salary) async {
    final pdf = pw.Document();
    final dateStr = DateFormat('dd MMM yyyy').format(salary.createdAt);
    final monthStr = _monthName(salary.month);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        build: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(20),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.black, width: 2),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('T-THREAD ERP', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                        pw.Text('Garments Manufacturing Unit', style: const pw.TextStyle(fontSize: 8)),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('SALARY SLIP', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                        pw.Text('Ref: ${salary.id.substring(0, 8).toUpperCase()}', style: const pw.TextStyle(fontSize: 8)),
                      ],
                    ),
                  ],
                ),
                pw.Divider(thickness: 1),
                pw.SizedBox(height: 10),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        _infoRow('Worker:', salary.workerName),
                        _infoRow('Period:', salary.weekStartDate != null 
                          ? 'Week ${salary.weekNumber} (${DateFormat('dd/MM').format(salary.weekStartDate!)} - ${DateFormat('dd/MM').format(salary.weekEndDate!)})'
                          : '${_monthName(salary.month)} ${salary.year}'
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        _infoRow('Date:', dateStr),
                        _infoRow('Type:', salary.type.toUpperCase().replaceAll('_', ' ')),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 15),
                pw.TableHelper.fromTextArray(
                  context: context,
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.black),
                  cellHeight: 20,
                  cellAlignments: {
                    0: pw.Alignment.centerLeft,
                    1: pw.Alignment.center,
                    2: pw.Alignment.centerRight,
                    3: pw.Alignment.centerRight,
                  },
                  headers: ['Process', 'Qty', 'Rate', 'Amount'],
                  data: salary.workItems.map((item) => [
                    item.processName,
                    item.pieces.toString(),
                    'Rs.${item.rate.toStringAsFixed(2)}',
                    'Rs.${item.amount.toStringAsFixed(2)}',
                  ]).toList(),
                ),
                pw.SizedBox(height: 10),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        _totalRow('Base Total:', 'Rs.${salary.baseSalary.toStringAsFixed(0)}'),
                        if (salary.otHours > 0) 
                          _totalRow('OT (${salary.otHours}h x ${salary.otRate}):', 'Rs.${(salary.otHours * salary.otRate).toStringAsFixed(0)}'),
                        pw.Divider(thickness: 1, indent: 50),
                        _totalRow('Gross Total:', 'Rs.${salary.totalSalary.toStringAsFixed(0)}', isBold: true),
                        _totalRow('Actually Paid:', 'Rs.${salary.paidAmount.toStringAsFixed(0)}', isBold: true),
                      ],
                    ),
                  ],
                ),
                pw.Spacer(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      children: [
                        pw.Container(
                          width: 80,
                          decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black))),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text('Worker Sign', style: const pw.TextStyle(fontSize: 8)),
                      ],
                    ),
                    pw.Column(
                      children: [
                        pw.Container(
                          width: 100,
                          decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black))),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text('Authorized Seal', style: const pw.TextStyle(fontSize: 8)),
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

    final filename = 'Salary_Slip_${salary.workerName}_Week${salary.weekNumber}.pdf';
    
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PdfViewerScreen(pdf: pdf, filename: filename),
      ),
    );
  }

  static Future<void> generateInvoice(BuildContext context, BillModel bill) async {
    final pdf = pw.Document();
    final dateStr = DateFormat('dd MMM yyyy').format(bill.createdAt);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(30),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('T-THREAD ERP', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                        pw.Text('T-Thread Garments Manufacturing', style: const pw.TextStyle(fontSize: 10)),
                        pw.Text('GSTIN: 33AAAAA1111A1Z1', style: const pw.TextStyle(fontSize: 10)),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('TAX INVOICE', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                        pw.Text('Invoice #: ${bill.invoiceNo}', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                        pw.Text('Date: $dateStr', style: const pw.TextStyle(fontSize: 10)),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 30),
                pw.Row(
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('BILL TO:', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700)),
                        pw.Text(bill.buyerName, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                        pw.Text('Order Ref: ${bill.orderNo}', style: const pw.TextStyle(fontSize: 10)),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 20),
                pw.TableHelper.fromTextArray(
                  context: context,
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey800),
                  cellHeight: 30,
                  headers: ['Description', 'Qty', 'Unit Price', 'Amount'],
                  data: bill.items.map((item) => [
                    item.description,
                    item.quantity.toString(),
                    'Rs.${item.unitPrice.toStringAsFixed(2)}',
                    'Rs.${item.amount.toStringAsFixed(2)}',
                  ]).toList(),
                ),
                pw.SizedBox(height: 20),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Container(
                      width: 200,
                      child: pw.Column(
                        children: [
                          _invoiceSummaryRow('Sub Total:', 'Rs.${bill.subTotal.toStringAsFixed(2)}'),
                          _invoiceSummaryRow('Discount:', '(-) Rs.${bill.discount.toStringAsFixed(2)}'),
                          _invoiceSummaryRow('GST (${bill.taxPercentage}%):', 'Rs.${bill.taxAmount.toStringAsFixed(2)}'),
                          pw.Divider(),
                          _invoiceSummaryRow('Grand Total:', 'Rs.${bill.grandTotal.toStringAsFixed(2)}', isBold: true),
                        ],
                      ),
                    ),
                  ],
                ),
                pw.Spacer(),
                pw.Text('Terms & Conditions:', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                pw.Bullet(text: 'Goods once sold will not be taken back.', style: const pw.TextStyle(fontSize: 8)),
                pw.Bullet(text: 'Subject to local jurisdiction.', style: const pw.TextStyle(fontSize: 8)),
                pw.SizedBox(height: 40),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Column(
                      children: [
                        pw.Text('For T-THREAD ERP', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                        pw.SizedBox(height: 30),
                        pw.Container(
                          width: 120,
                          decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black))),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text('Authorized Signatory', style: const pw.TextStyle(fontSize: 10)),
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

    final filename = 'Invoice_${bill.invoiceNo}_${bill.buyerName}.pdf';

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PdfViewerScreen(pdf: pdf, filename: filename),
      ),
    );
  }

  static Future<void> generateQcReport(BuildContext context, QcModel qc) async {
    final pdf = pw.Document();
    final dateStr = DateFormat('dd MMM yyyy').format(qc.date);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(30),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('T-THREAD ERP', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
                        pw.Text('QUALITY INSPECTION DIVISION', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('QC REPORT', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.green900)),
                        pw.Text('Report Date: $dateStr', style: const pw.TextStyle(fontSize: 10)),
                      ],
                    ),
                  ],
                ),
                pw.Divider(thickness: 2),
                pw.SizedBox(height: 15),

                // Report Details
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        _infoRow('Order No:', qc.orderNo),
                        _infoRow('Buyer:', qc.buyerName),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        _infoRow('Inspection:', qc.type.toUpperCase()),
                        _infoRow('Inspector:', qc.checkedBy),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 25),

                // Size-wise Table
                pw.Text('SIZE-WISE BREAKDOWN', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 10),
                pw.TableHelper.fromTextArray(
                  context: context,
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.black),
                  cellHeight: 25,
                  headers: ['Size', 'Order Quantity', 'Passed Quantity', 'Difference'],
                  data: qc.targetSizes.keys.map((size) {
                    final target = qc.targetSizes[size] ?? 0;
                    final pass = qc.passSizes[size] ?? 0;
                    final diff = target - pass;
                    return [
                      size,
                      target.toString(),
                      pass.toString(),
                      diff == 0 ? '-' : diff.toString(),
                    ];
                  }).toList(),
                ),

                pw.SizedBox(height: 30),

                // Final Findings
                pw.Container(
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400), borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8))),
                  child: pw.Column(
                    children: [
                      _invoiceSummaryRow('Total Pieces Ordered:', qc.totalTarget.toString()),
                      _invoiceSummaryRow('Total Pieces Passed:', qc.totalPass.toString(), isBold: true),
                      pw.Divider(),
                      _invoiceSummaryRow('Final Pass Rate:', '${qc.passPercent.toStringAsFixed(1)}%', isBold: true),
                    ],
                  ),
                ),

                pw.Spacer(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      children: [
                        pw.Container(
                          width: 120,
                          decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black))),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text('Quality Controller Sign', style: const pw.TextStyle(fontSize: 10)),
                      ],
                    ),
                    pw.Column(
                      children: [
                        pw.Container(
                          width: 120,
                          decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black))),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text('Plant Manager Approval', style: const pw.TextStyle(fontSize: 10)),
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

    final filename = 'QC_Report_${qc.orderNo}.pdf';

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PdfViewerScreen(pdf: pdf, filename: filename),
      ),
    );
  }

  static pw.Widget _invoiceSummaryRow(String label, String value, {bool isBold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: pw.TextStyle(fontSize: 10, fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal)),
          pw.Text(value, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }

  static pw.Widget _infoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Text('$label ', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
          pw.Text(value, style: const pw.TextStyle(fontSize: 9)),
        ],
      ),
    );
  }

  static pw.Widget _totalRow(String label, String value, {bool isBold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Text('$label ', style: pw.TextStyle(fontSize: 10, fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal)),
          pw.SizedBox(width: 20),
          pw.Text(value, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }

  static String _monthName(int m) => ['', 'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'][m];

  static Future<void> generateWeeklySalaryReport({
    required BuildContext context,
    required String weekLabel,
    required List<Map<String, dynamic>> data, // [{workerName, pieces, gross, advance, net}]
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Weekly Salary Report', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                pw.Text(weekLabel, style: const pw.TextStyle(fontSize: 14)),
              ],
            ),
          ),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.black),
            rowDecoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.5))),
            cellAlignment: pw.Alignment.centerLeft,
            headerAlignment: pw.Alignment.centerLeft,
            headers: ['Worker Name', 'Total Pieces', 'Gross Amount', 'Adv/Ded', 'Net Payable'],
            data: data.map((item) => [
              item['workerName'],
              item['pieces'].toString(),
              'Rs.${item['gross'].toStringAsFixed(0)}',
              'Rs.${item['advance'].toStringAsFixed(0)}',
              'Rs.${item['net'].toStringAsFixed(0)}',
            ]).toList(),
          ),
          pw.SizedBox(height: 30),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text('Total Disbursement:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text(
                    'Rs.${data.fold(0.0, (s, i) => s + i['net']).toStringAsFixed(0)}',
                    style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: PdfColors.blueGrey900),
                  ),
                ],
              ),
            ],
          ),
          pw.Footer(
            margin: const pw.EdgeInsets.only(top: 40),
            padding: const pw.EdgeInsets.only(top: 10),
            decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.grey300))),
            trailing: pw.Text('Authorized Signature', style: const pw.TextStyle(fontSize: 10)),
          ),
        ],
      ),
    );

    final filename = 'Weekly_Salary_${weekLabel.replaceAll(' ', '_')}.pdf';

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PdfViewerScreen(pdf: pdf, filename: filename),
      ),
    );
  }
}
