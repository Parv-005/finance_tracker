import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import '../../models/transaction.dart';
import 'analytics_calculator.dart';

class PdfExporter {
  PdfExporter._();

  static Future<String> export(List<TransactionModel> transactions) async {
    final pdf = pw.Document();

    final totalIncome = AnalyticsCalculator.totalIncome(transactions);
    final totalExpense = AnalyticsCalculator.totalExpenses(transactions);
    final bal = AnalyticsCalculator.balance(transactions);
    final topCategory = AnalyticsCalculator.highestSpendingCategory(transactions);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text('Finance Tracker Report',
                style: pw.TextStyle(
                    fontSize: 24, fontWeight: pw.FontWeight.bold)),
          ),
          pw.Paragraph(
              text: 'Generated: ${DateTime.now()}',
              style: const pw.TextStyle(color: PdfColors.grey)),
          pw.SizedBox(height: 20),
          pw.Header(level: 1, text: 'Summary'),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey),
            children: [
              _tableRow('Total Income', totalIncome.toStringAsFixed(2)),
              _tableRow('Total Expenses', totalExpense.toStringAsFixed(2)),
              _tableRow('Balance', bal.toStringAsFixed(2)),
              _tableRow('Top Category', topCategory),
              _tableRow(
                  'Transactions', transactions.length.toString()),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Header(level: 1, text: 'Transactions'),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey),
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(
                    color: PdfColors.grey100),
                children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text('Date',
                        style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text('Description',
                        style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text('Category',
                        style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text('Amount',
                        style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold)),
                  ),
                ],
              ),
              ...transactions.map((tx) {
                final date = tx.date.substring(0, 10);
                final type = tx.isIncome ? '+' : '-';
                return pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(date),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(tx.description),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(tx.category),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('$type${tx.amount.toStringAsFixed(2)}'),
                    ),
                  ],
                );
              }),
            ],
          ),
        ],
      ),
    );

    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/finance_tracker_report.pdf');
    await file.writeAsBytes(await pdf.save());
    return file.path;
  }

  static pw.TableRow _tableRow(String label, String value) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(label,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(value),
        ),
      ],
    );
  }
}
