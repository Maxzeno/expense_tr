import 'dart:convert';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../models/expense_entry.dart';
import '../utils/date_helpers.dart';
import '../utils/expense_display.dart';

class ExpenseExportService {
  const ExpenseExportService();

  Future<void> exportCsv(List<ExpenseEntry> expenses) async {
    final rows = <List<String>>[
      ['Title', 'Category', 'Amount', 'Frequency', 'Start date', 'Next due'],
      ...expenses.map(
        (expense) => [
          expense.title,
          expense.category,
          expense.amount.toStringAsFixed(2),
          expense.frequency.label,
          formatDisplayDate(expense.startDate),
          formatDisplayDate(
            expense.nextOccurrenceFrom(DateTime.now()) ?? expense.startDate,
          ),
        ],
      ),
    ];

    final csvContent = rows.map(_toCsvLine).join('\n');
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            Uint8List.fromList(utf8.encode(csvContent)),
            mimeType: 'text/csv',
          ),
        ],
        fileNameOverrides: ['expense-tracker-export.csv'],
        text: 'Expense Tracker CSV export',
        downloadFallbackEnabled: true,
      ),
    );
  }

  Future<void> exportPdf(List<ExpenseEntry> expenses) async {
    final document = pw.Document();
    final now = DateTime.now();

    document.addPage(
      pw.MultiPage(
        pageTheme: const pw.PageTheme(
          margin: pw.EdgeInsets.fromLTRB(28, 28, 28, 28),
        ),
        build: (context) => [
          pw.Text(
            'Expense Tracker Export',
            style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Text('Generated on ${formatDisplayDate(now)}'),
          pw.SizedBox(height: 18),
          if (expenses.isEmpty)
            pw.Text('No expenses available to export.')
          else
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColor.fromInt(0xFF0B6E6E),
              ),
              cellAlignment: pw.Alignment.centerLeft,
              headerAlignment: pw.Alignment.centerLeft,
              cellPadding: const pw.EdgeInsets.all(8),
              headers: const [
                'Title',
                'Category',
                'Amount',
                'Frequency',
                'Start date',
                'Next due',
              ],
              data: expenses
                  .map(
                    (expense) => [
                      expense.title,
                      expense.category,
                      formatNaira(expense.amount),
                      expense.frequency.label,
                      formatDisplayDate(expense.startDate),
                      formatDisplayDate(
                        expense.nextOccurrenceFrom(now) ?? expense.startDate,
                      ),
                    ],
                  )
                  .toList(),
            ),
        ],
      ),
    );

    final bytes = await document.save();
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            Uint8List.fromList(bytes),
            mimeType: 'application/pdf',
          ),
        ],
        fileNameOverrides: ['expense-tracker-export.pdf'],
        text: 'Expense Tracker PDF export',
        downloadFallbackEnabled: true,
      ),
    );
  }

  String _toCsvLine(List<String> columns) {
    return columns
        .map((column) => '"${column.replaceAll('"', '""')}"')
        .join(',');
  }
}
