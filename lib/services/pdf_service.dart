import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PDFService {
  static final PDFService instance = PDFService._init();
  PDFService._init();

  pw.TextStyle _titleStyle() => pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900);
  pw.TextStyle _subtitleStyle() => pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700);
  pw.TextStyle _normalStyle() => pw.TextStyle(fontSize: 11, color: PdfColors.black);
  pw.TextStyle _boldStyle() => pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: PdfColors.black);

  // Helper to print academy header
  pw.Widget _buildHeader(String title) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Text('THE EXCELLENT SCIENCE ACADEMY CHINIOT', style: _titleStyle()),
        pw.Text('Quality Education Offline-First Manager', style: _subtitleStyle()),
        pw.SizedBox(height: 10),
        pw.Divider(color: PdfColors.blue800, thickness: 2),
        pw.SizedBox(height: 10),
        pw.Text(title, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
        pw.SizedBox(height: 15),
      ],
    );
  }

  // 1. Result Card PDF Generator
  Future<void> generateResultCard({
    required String studentName,
    required String rollNumber,
    required String studentClass,
    required String section,
    required String examName,
    required Map<String, Map<String, dynamic>> subjectMarks, // Map<Subject, {obtained: double, total: double}>
    required String percentage,
    required String grade,
    required String position,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          final markRows = subjectMarks.entries.map((entry) {
            final sub = entry.key;
            final obtained = entry.value['obtained'] ?? 0.0;
            final total = entry.value['total'] ?? 100.0;
            final pct = (obtained / total * 100).toStringAsFixed(1);
            return pw.TableRow(
              children: [
                pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text(sub, style: _normalStyle())),
                pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text(obtained.toString(), style: _normalStyle(), textAlign: pw.TextAlign.center)),
                pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text(total.toString(), style: _normalStyle(), textAlign: pw.TextAlign.center)),
                pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('$pct%', style: _normalStyle(), textAlign: pw.TextAlign.center)),
              ],
            );
          }).toList();

          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader('STUDENT RESULT CARD'),
              // Student details
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Student Name: $studentName', style: _boldStyle()),
                      pw.Text('Roll Number: $rollNumber', style: _normalStyle()),
                      pw.Text('Class: $studentClass', style: _normalStyle()),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Exam Name: $examName', style: _boldStyle()),
                      pw.Text('Section: $section', style: _normalStyle()),
                      pw.Text('Date: ${DateTime.now().toLocal().toString().split(' ')[0]}', style: _normalStyle()),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 20),
              // Marks Table
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey400),
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Subject', style: _boldStyle())),
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Obtained Marks', style: _boldStyle(), textAlign: pw.TextAlign.center)),
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Total Marks', style: _boldStyle(), textAlign: pw.TextAlign.center)),
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('Percentage', style: _boldStyle(), textAlign: pw.TextAlign.center)),
                    ],
                  ),
                  ...markRows,
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Divider(color: PdfColors.grey300),
              pw.SizedBox(height: 10),
              // Summary
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Overall Percentage: $percentage%', style: _boldStyle()),
                  pw.Text('Grade: $grade', style: _boldStyle()),
                  pw.Text('Class Position: $position', style: _boldStyle()),
                ],
              ),
              pw.SizedBox(height: 40),
              // Signatures
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(children: [pw.SizedBox(width: 120, child: pw.Divider(color: PdfColors.black)), pw.Text('Class Teacher', style: _normalStyle())]),
                  pw.Column(children: [pw.SizedBox(width: 120, child: pw.Divider(color: PdfColors.black)), pw.Text('Controller Exams', style: _normalStyle())]),
                  pw.Column(children: [pw.SizedBox(width: 120, child: pw.Divider(color: PdfColors.black)), pw.Text('Principal Signature', style: _normalStyle())]),
                ],
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'result_card_$rollNumber.pdf',
    );
  }

  // 2. Fee Receipt PDF Generator
  Future<void> generateFeeReceipt({
    required String studentName,
    required String rollNumber,
    required String studentClass,
    required String section,
    required String month,
    required int year,
    required double amountDue,
    required double amountPaid,
    required String status,
    String? paymentDate,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader('FEE PAYMENT RECEIPT'),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Roll No: $rollNumber', style: _boldStyle()),
                  pw.Text('Date: ${paymentDate ?? 'Unpaid'}', style: _normalStyle()),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Text('Student Name: $studentName', style: _normalStyle()),
              pw.Text('Class & Section: $studentClass ($section)', style: _normalStyle()),
              pw.Text('Billing Period: $month $year', style: _normalStyle()),
              pw.SizedBox(height: 15),
              pw.Divider(color: PdfColors.grey300),
              pw.SizedBox(height: 5),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Amount Due:', style: _normalStyle()),
                  pw.Text('Rs. ${amountDue.toStringAsFixed(0)}', style: _boldStyle()),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Amount Paid:', style: _normalStyle()),
                  pw.Text('Rs. ${amountPaid.toStringAsFixed(0)}', style: _boldStyle()),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Outstanding Balance:', style: _normalStyle()),
                  pw.Text('Rs. ${(amountDue - amountPaid).toStringAsFixed(0)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.red900)),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Divider(color: PdfColors.grey300),
              pw.SizedBox(height: 10),
              pw.Container(
                alignment: pw.Alignment.center,
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  color: status == 'Paid' ? PdfColors.green100 : PdfColors.red100,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                ),
                child: pw.Text(
                  'STATUS: ${status.toUpperCase()}',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: status == 'Paid' ? PdfColors.green900 : PdfColors.red900),
                ),
              ),
              pw.SizedBox(height: 30),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Column(
                  children: [
                    pw.SizedBox(width: 100, child: pw.Divider(color: PdfColors.black)),
                    pw.Text('Accounts Officer', style: _normalStyle()),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'fee_receipt_$rollNumber.pdf',
    );
  }

  // 3. Teacher Salary Slip PDF Generator
  Future<void> generateSalarySlip({
    required String teacherName,
    required String month,
    required int year,
    required String assignedSubject,
    required double totalFeeCollection,
    required double academyShare,
    required double remainingPool,
    required double salaryAmount,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader('TEACHER SALARY SLIP'),
              pw.Text('Teacher Name: $teacherName', style: _boldStyle()),
              pw.Text('Assigned Subject: $assignedSubject', style: _normalStyle()),
              pw.Text('Salary Month: $month $year', style: _normalStyle()),
              pw.SizedBox(height: 20),
              pw.Text('CALCULATION DETAILS', style: _boldStyle()),
              pw.Divider(color: PdfColors.grey300),
              pw.SizedBox(height: 5),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Total Academy Monthly Fee Collection:', style: _normalStyle()),
                  pw.Text('Rs. ${totalFeeCollection.toStringAsFixed(0)}', style: _normalStyle()),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Academy Share (33%):', style: _normalStyle()),
                  pw.Text('Rs. ${academyShare.toStringAsFixed(0)}', style: _normalStyle()),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Teaching Remainder Pool (67%):', style: _normalStyle()),
                  pw.Text('Rs. ${remainingPool.toStringAsFixed(0)}', style: _normalStyle()),
                ],
              ),
              pw.Divider(color: PdfColors.grey300),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Teacher Net Calculated Salary:', style: _boldStyle()),
                  pw.Text('Rs. ${salaryAmount.toStringAsFixed(0)}', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.green900)),
                ],
              ),
              pw.SizedBox(height: 50),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(children: [pw.SizedBox(width: 120, child: pw.Divider(color: PdfColors.black)), pw.Text('Teacher Signature', style: _normalStyle())]),
                  pw.Column(children: [pw.SizedBox(width: 120, child: pw.Divider(color: PdfColors.black)), pw.Text('Admin Approval', style: _normalStyle())]),
                ],
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'salary_slip_${teacherName.replaceAll(' ', '_')}.pdf',
    );
  }

  // 4. General Table Report PDF Generator
  Future<void> generateTableReport({
    required String reportTitle,
    required List<String> headers,
    required List<List<String>> rows,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          final tableRows = rows.map((row) {
            return pw.TableRow(
              children: row.map((cell) {
                return pw.Padding(
                  padding: const pw.EdgeInsets.all(5),
                  child: pw.Text(cell, style: _normalStyle()),
                );
              }).toList(),
            );
          }).toList();

          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader(reportTitle),
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey400),
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                    children: headers.map((h) {
                      return pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text(h, style: _boldStyle()),
                      );
                    }).toList(),
                  ),
                  ...tableRows,
                ],
              ),
              pw.SizedBox(height: 40),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text('Report Generated: ${DateTime.now().toLocal().toString()}', style: pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: '${reportTitle.toLowerCase().replaceAll(' ', '_')}.pdf',
    );
  }
}
