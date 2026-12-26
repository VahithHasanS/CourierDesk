import 'dart:typed_data';

import 'package:barcode/barcode.dart' as barcode;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart' as pdf;
import 'package:pdf/widgets.dart' as pw;

import '../demo/insights.dart';
import '../demo/models.dart';
import '../utils/display_case.dart';
import '../utils/money.dart';

/// Printed documents (ADR-015): A5 portrait bills and statements for a
/// normal office printer. Amounts use "Rs." because the PDF built-in fonts
/// are Latin-1; layout is black/grey so it prints cleanly in monochrome.
abstract final class BillPdf {
  static final _dateFormat = DateFormat('dd MMM yyyy');
  static final _dateTimeFormat = DateFormat('dd MMM yyyy, hh:mm a');

  static const _a5 = pdf.PdfPageFormat.a5;
  static final _marginFormat = _a5.copyWith(
    marginTop: 34,
    marginBottom: 34,
    marginLeft: 34,
    marginRight: 34,
  );

  static final _regular = pw.Font.helvetica();
  static final _bold = pw.Font.helveticaBold();
  static final _italic = pw.Font.helveticaOblique();

  static pw.TextStyle _style(
    double size, {
    pw.Font? font,
    pdf.PdfColor? color,
  }) => pw.TextStyle(font: font ?? _regular, fontSize: size, color: color);

  /// `Rs. 1,850` (whole) or `Rs. 1,850.50` when paise are nonzero.
  static String rupees(int paise) {
    final text = Money.format(paise, decimals: paise % 100 != 0);
    return 'Rs. ${text.replaceAll('₹', '').trim()}';
  }

  static pw.Widget _header(String businessName, String branchLine) {
    return pw.Column(
      children: [
        pw.Text(
          businessName.toUpperCase(),
          style: _style(19, font: _bold),
          textAlign: pw.TextAlign.center,
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          displayUpper(branchLine),
          style: _style(9.5, color: pdf.PdfColors.grey700),
          textAlign: pw.TextAlign.center,
        ),
        pw.SizedBox(height: 7),
        pw.Container(height: 2, color: pdf.PdfColors.black),
        pw.SizedBox(height: 2),
        pw.Container(height: 0.7, color: pdf.PdfColors.black),
      ],
    );
  }

  static pw.Widget _partyBox(String title, List<String> lines) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: pdf.PdfColors.grey500, width: 0.7),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: _style(8, font: _bold, color: pdf.PdfColors.grey700),
          ),
          pw.SizedBox(height: 3),
          for (var i = 0; i < lines.length; i++)
            pw.Text(
              lines[i],
              style: _style(i == 0 ? 11 : 9.5, font: i == 0 ? _bold : _regular),
            ),
        ],
      ),
    );
  }

  static String _weightText(int? grams) {
    if (grams == null) return '-';
    final kg = grams / 1000;
    return '${kg.toStringAsFixed(kg == kg.roundToDouble() ? 0 : 2)} kg';
  }

  static String _statusText(Bill bill) => switch (bill.paymentStatus) {
    PaymentStatus.amountPending => 'AMOUNT PENDING',
    PaymentStatus.paid => 'PAID',
    PaymentStatus.pending => 'PARTLY PAID',
    PaymentStatus.unpaid => 'UNPAID',
  };

  /// One-page A5 bill/invoice for [bill], with its payment ledger history.
  static Future<Uint8List> buildBill({
    required Bill bill,
    required String businessName,
    String branchLine = 'Courier Service, Namakkal',
    List<BillPayment> payments = const [],
  }) async {
    final doc = pw.Document(title: 'Bill ${bill.billNo}', author: businessName);
    final balanceLabel = !bill.actualKnown
        ? 'Amount pending'
        : bill.duePaise > 0
        ? 'Balance due'
        : bill.excessPaise > 0
        ? 'Excess received'
        : 'Settled';

    doc.addPage(
      pw.Page(
        pageFormat: _marginFormat,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            _header(businessName, branchLine),
            pw.SizedBox(height: 10),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Bill No: ${bill.billNo}',
                  style: _style(12, font: _bold),
                ),
                pw.Text(
                  _dateFormat.format(bill.bookingDate),
                  style: _style(11, font: _bold),
                ),
              ],
            ),
            pw.SizedBox(height: 8),
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: _partyBox('FROM (BOOKED BY)', [
                    displayUpper(bill.fromName),
                    displayUpper(bill.fromCity),
                    if (bill.fromPhone.isNotEmpty) bill.fromPhone,
                  ]),
                ),
                pw.SizedBox(width: 10),
                pw.Expanded(
                  child: _partyBox('TO (DELIVER TO)', [
                    displayUpper(bill.toName),
                    displayUpper(bill.toCity),
                    if (bill.toPhone.isNotEmpty) bill.toPhone,
                  ]),
                ),
              ],
            ),
            pw.SizedBox(height: 10),
            pw.TableHelper.fromTextArray(
              headers: const [
                'Source',
                'Account',
                'Pay method',
                'Weight',
                'Tracking',
              ],
              data: [
                [
                  bill.source,
                  bill.account,
                  bill.paymentMethod,
                  _weightText(bill.weightGrams),
                  bill.trackingStatus.label,
                ],
              ],
              headerStyle: _style(8.5, font: _bold),
              cellStyle: _style(9),
              headerDecoration: const pw.BoxDecoration(
                color: pdf.PdfColors.grey300,
              ),
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.centerLeft,
                2: pw.Alignment.centerLeft,
                3: pw.Alignment.centerRight,
                4: pw.Alignment.centerLeft,
              },
              border: pw.TableBorder.all(
                color: pdf.PdfColors.grey500,
                width: 0.7,
              ),
            ),
            if (bill.trackingId != null && bill.trackingId!.isNotEmpty) ...[
              pw.SizedBox(height: 8),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Container(
                    width: 150,
                    height: 34,
                    child: pw.BarcodeWidget(
                      barcode: barcode.Barcode.code128(),
                      data: bill.trackingId!,
                      drawText: false,
                    ),
                  ),
                  pw.SizedBox(width: 10),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'TRACKING ID',
                        style: _style(
                          7.5,
                          font: _bold,
                          color: pdf.PdfColors.grey700,
                        ),
                      ),
                      pw.Text(bill.trackingId!, style: _style(12, font: _bold)),
                    ],
                  ),
                ],
              ),
            ],
            pw.SizedBox(height: 12),
            pw.TableHelper.fromTextArray(
              data: [
                [
                  'Parcel charges (Actual)',
                  bill.actualKnown ? rupees(bill.actualPaise) : 'Pending',
                ],
                ['Paid', rupees(bill.paidPaise)],
              ],
              cellStyle: _style(10.5),
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.centerRight,
              },
              border: pw.TableBorder.all(
                color: pdf.PdfColors.grey500,
                width: 0.7,
              ),
            ),
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 5,
              ),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: pdf.PdfColors.grey500, width: 0.7),
                color: pdf.PdfColors.grey200,
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(balanceLabel, style: _style(11, font: _bold)),
                  pw.Text(
                    !bill.actualKnown
                        ? '-'
                        : rupees(
                            balanceLabel == 'Balance due'
                                ? bill.duePaise
                                : bill.excessPaise,
                          ),
                    style: _style(11, font: _bold),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Text(
                    bill.actualKnown
                        ? 'Amount in words: '
                              '${Money.amountInWords(bill.actualPaise)}'
                        : 'Amount in words: to be confirmed with the customer.',
                    style: _style(9.5, font: _italic),
                  ),
                ),
                pw.SizedBox(width: 12),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(
                      color: pdf.PdfColors.black,
                      width: 1.4,
                    ),
                  ),
                  child: pw.Text(
                    _statusText(bill),
                    style: _style(11, font: _bold),
                  ),
                ),
              ],
            ),
            if (payments.isNotEmpty) ...[
              pw.SizedBox(height: 12),
              pw.Text('Payments received', style: _style(10, font: _bold)),
              pw.SizedBox(height: 4),
              pw.TableHelper.fromTextArray(
                headers: const ['Date', 'Method', 'Amount'],
                data: [
                  for (final p in payments)
                    [
                      _dateTimeFormat.format(p.paidAt),
                      p.method,
                      rupees(p.amountPaise),
                    ],
                ],
                headerStyle: _style(8.5, font: _bold),
                cellStyle: _style(9),
                headerDecoration: const pw.BoxDecoration(
                  color: pdf.PdfColors.grey300,
                ),
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                  1: pw.Alignment.centerLeft,
                  2: pw.Alignment.centerRight,
                },
                border: pw.TableBorder.all(
                  color: pdf.PdfColors.grey500,
                  width: 0.7,
                ),
              ),
            ],
            if (bill.remarks.isNotEmpty) ...[
              pw.SizedBox(height: 10),
              pw.Text(
                'Remarks: ${displayUpper(bill.remarks)}',
                style: _style(9.5, font: _italic),
              ),
            ],
            pw.Spacer(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Container(
                      width: 130,
                      decoration: const pw.BoxDecoration(
                        border: pw.Border(top: pw.BorderSide(width: 0.7)),
                      ),
                      child: pw.SizedBox(height: 4),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      'For ${displayUpper(businessName)}',
                      style: _style(9),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Container(
                      width: 130,
                      decoration: const pw.BoxDecoration(
                        border: pw.Border(top: pw.BorderSide(width: 0.7)),
                      ),
                      child: pw.SizedBox(height: 4),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text('Receiver signature', style: _style(9)),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 10),
            pw.Text(
              'Please quote the Bill No. for enquiries. '
              'Goods booked at owner\'s risk unless otherwise agreed.',
              style: _style(8, font: _italic, color: pdf.PdfColors.grey700),
              textAlign: pw.TextAlign.center,
            ),
          ],
        ),
      ),
    );
    return doc.save();
  }

  /// Bulk bill receipt: one entry covering many documents, with every
  /// completed document listed. A5 portrait, paginated when the list is long.
  static Future<Uint8List> buildBulkReceipt({
    required Bill bill,
    required String businessName,
    String branchLine = 'Courier Service, Namakkal',
    List<BulkDocument> documents = const [],
    List<BillPayment> payments = const [],
  }) async {
    final doc = pw.Document(
      title: 'Bulk bill ${bill.billNo}',
      author: businessName,
    );
    final completed = documents.length;
    final balanceLabel = !bill.actualKnown
        ? 'Amount pending'
        : bill.duePaise > 0
        ? 'Balance due'
        : bill.excessPaise > 0
        ? 'Excess received'
        : 'Settled';

    doc.addPage(
      pw.MultiPage(
        pageFormat: _marginFormat,
        header: (context) => pw.Column(
          children: [_header(businessName, branchLine), pw.SizedBox(height: 8)],
        ),
        footer: (context) => pw.Text(
          'Page ${context.pageNumber} of ${context.pagesCount}',
          style: _style(8, color: pdf.PdfColors.grey700),
          textAlign: pw.TextAlign.center,
        ),
        build: (context) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('BULK RECEIPT', style: _style(14, font: _bold)),
              pw.Text(
                '${bill.billNo} · ${_dateFormat.format(bill.bookingDate)}',
                style: _style(10, font: _bold),
              ),
            ],
          ),
          pw.SizedBox(height: 8),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: _partyBox('FROM (BOOKED BY)', [
                  displayUpper(bill.fromName),
                  displayUpper(bill.fromCity),
                  if (bill.fromPhone.isNotEmpty) bill.fromPhone,
                ]),
              ),
              pw.SizedBox(width: 10),
              pw.Expanded(
                child: _partyBox('BULK SUMMARY', [
                  '${bill.quantity} documents',
                  '$completed completed · ${bill.quantity - completed} open',
                  '${bill.source} · ${bill.account}',
                ]),
              ),
            ],
          ),
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            data: [
              [
                'Parcel charges (Actual)',
                bill.actualKnown ? rupees(bill.actualPaise) : 'Pending',
              ],
              ['Paid', rupees(bill.paidPaise)],
              [
                balanceLabel,
                !bill.actualKnown
                    ? '-'
                    : rupees(
                        balanceLabel == 'Balance due'
                            ? bill.duePaise
                            : bill.excessPaise,
                      ),
              ],
            ],
            cellStyle: _style(10.5),
            cellAlignments: {
              0: pw.Alignment.centerLeft,
              1: pw.Alignment.centerRight,
            },
            border: pw.TableBorder.all(
              color: pdf.PdfColors.grey500,
              width: 0.7,
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Text(
                  bill.actualKnown
                      ? 'Amount in words: '
                            '${Money.amountInWords(bill.actualPaise)}'
                      : 'Amount in words: to be confirmed with the customer.',
                  style: _style(9.5, font: _italic),
                ),
              ),
              pw.SizedBox(width: 12),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: pdf.PdfColors.black, width: 1.4),
                ),
                child: pw.Text(
                  _statusText(bill),
                  style: _style(11, font: _bold),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 14),
          pw.Text(
            'Documents completed ($completed of ${bill.quantity})',
            style: _style(11, font: _bold),
          ),
          pw.SizedBox(height: 4),
          if (documents.isEmpty)
            pw.Text(
              'No documents have been completed yet. Complete each document '
              'in CourierDesk as it arrives.',
              style: _style(9.5, font: _italic),
            )
          else
            pw.TableHelper.fromTextArray(
              headers: const [
                '#',
                'Consignee',
                'City',
                'Tracking ID',
                'Status',
              ],
              data: [
                for (var i = 0; i < documents.length; i++)
                  [
                    '${i + 1}',
                    displayUpper(documents[i].toName),
                    displayUpper(documents[i].toCity),
                    documents[i].trackingId ?? '-',
                    documents[i].status.label,
                  ],
              ],
              headerStyle: _style(8.5, font: _bold),
              cellStyle: _style(9),
              headerDecoration: const pw.BoxDecoration(
                color: pdf.PdfColors.grey300,
              ),
              cellAlignments: {
                0: pw.Alignment.centerRight,
                1: pw.Alignment.centerLeft,
                2: pw.Alignment.centerLeft,
                3: pw.Alignment.centerLeft,
                4: pw.Alignment.centerLeft,
              },
              border: pw.TableBorder.all(
                color: pdf.PdfColors.grey500,
                width: 0.7,
              ),
            ),
          if (payments.isNotEmpty) ...[
            pw.SizedBox(height: 12),
            pw.Text('Payments received', style: _style(10, font: _bold)),
            pw.SizedBox(height: 4),
            pw.TableHelper.fromTextArray(
              headers: const ['Date', 'Method', 'Amount'],
              data: [
                for (final p in payments)
                  [
                    _dateTimeFormat.format(p.paidAt),
                    p.method,
                    rupees(p.amountPaise),
                  ],
              ],
              headerStyle: _style(8.5, font: _bold),
              cellStyle: _style(9),
              headerDecoration: const pw.BoxDecoration(
                color: pdf.PdfColors.grey300,
              ),
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.centerLeft,
                2: pw.Alignment.centerRight,
              },
              border: pw.TableBorder.all(
                color: pdf.PdfColors.grey500,
                width: 0.7,
              ),
            ),
          ],
          if (bill.remarks.isNotEmpty) ...[
            pw.SizedBox(height: 10),
            pw.Text(
              'Remarks: ${displayUpper(bill.remarks)}',
              style: _style(9.5, font: _italic),
            ),
          ],
          pw.SizedBox(height: 24),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Container(
                    width: 130,
                    decoration: const pw.BoxDecoration(
                      border: pw.Border(top: pw.BorderSide(width: 0.7)),
                    ),
                    child: pw.SizedBox(height: 4),
                  ),
                  pw.SizedBox(height: 3),
                  pw.Text(
                    'For ${displayUpper(businessName)}',
                    style: _style(9),
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Container(
                    width: 130,
                    decoration: const pw.BoxDecoration(
                      border: pw.Border(top: pw.BorderSide(width: 0.7)),
                    ),
                    child: pw.SizedBox(height: 4),
                  ),
                  pw.SizedBox(height: 3),
                  pw.Text('Receiver signature', style: _style(9)),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            'One bulk receipt covers every document listed above. '
            'Keep it for settlement and follow-up.',
            style: _style(8, font: _italic, color: pdf.PdfColors.grey700),
            textAlign: pw.TextAlign.center,
          ),
        ],
      ),
    );
    return doc.save();
  }

  /// Multi-page A5 statement (dues, weekly settlement, monthly summary).
  /// [rows] are pre-formatted strings; the last column is right-aligned.
  static Future<Uint8List> buildStatement({
    required String title,
    required String periodLabel,
    required String businessName,
    String branchLine = 'Courier Service, Namakkal',
    required List<String> headers,
    required List<List<String>> rows,
    required String totalLabel,
    required String totalText,
  }) async {
    final doc = pw.Document(title: title, author: businessName);
    doc.addPage(
      pw.MultiPage(
        pageFormat: _marginFormat,
        header: (context) => pw.Column(
          children: [
            _header(businessName, branchLine),
            pw.SizedBox(height: 8),
            pw.Text(title, style: _style(14, font: _bold)),
            pw.SizedBox(height: 2),
            pw.Text(
              periodLabel,
              style: _style(9.5, color: pdf.PdfColors.grey700),
            ),
            pw.SizedBox(height: 8),
          ],
        ),
        footer: (context) => pw.Text(
          'Page ${context.pageNumber} of ${context.pagesCount}',
          style: _style(8, color: pdf.PdfColors.grey700),
          textAlign: pw.TextAlign.center,
        ),
        build: (context) => [
          if (rows.isEmpty)
            pw.Text('No records for this period.', style: _style(10))
          else
            pw.TableHelper.fromTextArray(
              headers: headers,
              data: rows,
              headerStyle: _style(8.5, font: _bold),
              cellStyle: _style(9.5),
              headerDecoration: const pw.BoxDecoration(
                color: pdf.PdfColors.grey300,
              ),
              cellAlignments: {
                for (var i = 0; i < headers.length; i++)
                  i: i == headers.length - 1
                      ? pw.Alignment.centerRight
                      : pw.Alignment.centerLeft,
              },
              border: pw.TableBorder.all(
                color: pdf.PdfColors.grey500,
                width: 0.7,
              ),
            ),
          pw.SizedBox(height: 12),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(totalLabel, style: _style(11.5, font: _bold)),
              pw.Text(totalText, style: _style(12, font: _bold)),
            ],
          ),
        ],
      ),
    );
    return doc.save();
  }

  /// A4 business report for Reports → Export PDF: period summary, the three
  /// breakdowns (booked by / account type / payment method) and every bill
  /// in the period. Amount-pending bills list their amount as pending and
  /// contribute only to booking counts.
  static Future<Uint8List> buildReport({
    required String businessName,
    String branchLine = 'Courier Service, Namakkal',
    required String title,
    required String periodLabel,
    required BusinessMetrics metrics,
    required List<BreakdownSlice> sourceSlices,
    required List<BreakdownSlice> accountSlices,
    required List<BreakdownSlice> paymentSlices,
    required List<Bill> bills,
  }) async {
    final doc = pw.Document(title: title, author: businessName);
    final a4 = pdf.PdfPageFormat.a4.copyWith(
      marginTop: 36,
      marginBottom: 36,
      marginLeft: 36,
      marginRight: 36,
    );

    pw.Widget breakdownTable(String heading, List<BreakdownSlice> slices) {
      return pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(heading, style: _style(11, font: _bold)),
          pw.SizedBox(height: 4),
          if (slices.isEmpty)
            pw.Text('No data in this period.', style: _style(9.5))
          else
            pw.TableHelper.fromTextArray(
              headers: const ['', 'Bookings', 'Amount'],
              data: [
                for (final slice in slices)
                  [
                    slice.label,
                    '${slice.count}',
                    slice.amountPaise == 0 && slice.count > 0
                        ? '—'
                        : rupees(slice.amountPaise),
                  ],
              ],
              headerStyle: _style(8.5, font: _bold),
              cellStyle: _style(9.5),
              headerDecoration: const pw.BoxDecoration(
                color: pdf.PdfColors.grey300,
              ),
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.centerRight,
                2: pw.Alignment.centerRight,
              },
              border: pw.TableBorder.all(
                color: pdf.PdfColors.grey500,
                width: 0.7,
              ),
            ),
          pw.SizedBox(height: 12),
        ],
      );
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: a4,
        header: (context) => pw.Column(
          children: [
            _header(businessName, branchLine),
            pw.SizedBox(height: 8),
            pw.Text(title, style: _style(15, font: _bold)),
            pw.SizedBox(height: 2),
            pw.Text(
              periodLabel,
              style: _style(9.5, color: pdf.PdfColors.grey700),
            ),
            pw.SizedBox(height: 10),
          ],
        ),
        footer: (context) => pw.Text(
          'Page ${context.pageNumber} of ${context.pagesCount}',
          style: _style(8, color: pdf.PdfColors.grey700),
          textAlign: pw.TextAlign.center,
        ),
        build: (context) => [
          pw.Text('Summary', style: _style(12, font: _bold)),
          pw.SizedBox(height: 4),
          pw.TableHelper.fromTextArray(
            headers: const ['Measure', 'Value'],
            data: [
              ['Bookings (documents)', '${metrics.bookingCount}'],
              ['Bill records', '${metrics.billCount}'],
              ['Gross bookings', rupees(metrics.grossPaise)],
              ['Collected', rupees(metrics.collectedPaise)],
              ['Outstanding', rupees(metrics.outstandingPaise)],
              ['Commission (branch share)', rupees(metrics.commissionPaise)],
              ['Courier payable', rupees(metrics.courierPayablePaise)],
              ['Expenses', rupees(metrics.expensesPaise)],
              ['Net profit', rupees(metrics.netProfitPaise)],
            ],
            headerStyle: _style(8.5, font: _bold),
            cellStyle: _style(9.5),
            headerDecoration: const pw.BoxDecoration(
              color: pdf.PdfColors.grey300,
            ),
            cellAlignments: {
              0: pw.Alignment.centerLeft,
              1: pw.Alignment.centerRight,
            },
            border: pw.TableBorder.all(
              color: pdf.PdfColors.grey500,
              width: 0.7,
            ),
          ),
          pw.SizedBox(height: 14),
          breakdownTable('Booked by', sourceSlices),
          breakdownTable('Account type', accountSlices),
          breakdownTable('Payment methods (from payments)', paymentSlices),
          pw.Text('Bills in this period', style: _style(12, font: _bold)),
          pw.SizedBox(height: 4),
          if (bills.isEmpty)
            pw.Text('No bills in this period.', style: _style(9.5))
          else
            pw.TableHelper.fromTextArray(
              headers: const [
                'Date',
                'Bill No',
                'From',
                'To / Documents',
                'Amount',
                'Paid',
                'Status',
              ],
              data: [
                for (final bill in bills)
                  [
                    _dateFormat.format(bill.bookingDate),
                    bill.billNo,
                    displayUpper(bill.fromName),
                    bill.isBulk
                        ? '${bill.quantity} documents'
                        : '${displayUpper(bill.toName)}, ${displayUpper(bill.toCity)}',
                    bill.actualKnown
                        ? rupees(bill.actualPaise)
                        : 'Amount pending',
                    rupees(bill.paidPaise),
                    _statusText(bill),
                  ],
              ],
              headerStyle: _style(8, font: _bold),
              cellStyle: _style(8.5),
              headerDecoration: const pw.BoxDecoration(
                color: pdf.PdfColors.grey300,
              ),
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.centerLeft,
                2: pw.Alignment.centerLeft,
                3: pw.Alignment.centerLeft,
                4: pw.Alignment.centerRight,
                5: pw.Alignment.centerRight,
                6: pw.Alignment.centerLeft,
              },
              border: pw.TableBorder.all(
                color: pdf.PdfColors.grey500,
                width: 0.7,
              ),
            ),
        ],
      ),
    );
    return doc.save();
  }

  /// Remittance statement for a saved period snapshot (schema v7): the
  /// same A5 statement family as dues/settlement, with the payable
  /// remainder as the total. Amount-pending exclusions are named.
  static Future<Uint8List> buildRemittanceStatement({
    required Remittance remittance,
    required String businessName,
    String branchLine = 'Courier Service, Namakkal',
  }) {
    final period =
        '${_dateFormat.format(remittance.periodStart)} – '
        '${_dateFormat.format(remittance.periodEnd)}';
    return buildStatement(
      title: 'Remittance statement',
      periodLabel:
          period +
          (remittance.excludedPendingCount > 0
              ? ' · ${remittance.excludedPendingCount} amount-pending bill(s) excluded'
              : ''),
      businessName: businessName,
      branchLine: branchLine,
      headers: const ['Item', 'Amount'],
      rows: [
        ['Booked value (gross)', rupees(remittance.grossPaise)],
        ['Commission retained by branch', rupees(remittance.commissionPaise)],
        [
          'Bills / bookings in period',
          '${remittance.billCount} / ${remittance.bookingCount}',
        ],
        if (remittance.note.isNotEmpty) ['Note', remittance.note],
      ],
      totalLabel: 'Payable to courier',
      totalText: rupees(remittance.payablePaise),
    );
  }

  /// Customer invoice (schema v7): frozen lines for one customer and
  /// period on the A5 bill layout, with the total in words.
  static Future<Uint8List> buildInvoice({
    required Invoice invoice,
    required String businessName,
    String branchLine = 'Courier Service, Namakkal',
  }) async {
    final doc = pw.Document(
      title: 'Invoice ${invoice.number}',
      author: businessName,
    );
    doc.addPage(
      pw.MultiPage(
        pageFormat: _marginFormat,
        header: (context) => pw.Column(
          children: [
            _header(businessName, branchLine),
            pw.SizedBox(height: 8),
            pw.Text(
              'INVOICE ${invoice.number}',
              style: _style(14, font: _bold),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              '${_dateFormat.format(invoice.fromDate)} – '
              '${_dateFormat.format(invoice.toDate)}',
              style: _style(9.5, color: pdf.PdfColors.grey700),
            ),
            pw.SizedBox(height: 8),
          ],
        ),
        footer: (context) => pw.Text(
          'Page ${context.pageNumber} of ${context.pagesCount}',
          style: _style(8, color: pdf.PdfColors.grey700),
          textAlign: pw.TextAlign.center,
        ),
        build: (context) => [
          _partyBox('Billed to', [
            displayUpper(invoice.customerName),
            if (invoice.customerPhone.isNotEmpty) invoice.customerPhone,
            'Issued ${_dateFormat.format(invoice.createdAt)}',
          ]),
          pw.SizedBox(height: 10),
          pw.TableHelper.fromTextArray(
            headers: const [
              'Date',
              'Bill no',
              'Consignee',
              'Amount',
              'Paid',
              'Due',
            ],
            data: [
              for (final line in invoice.lines)
                [
                  _dateFormat.format(line.date),
                  line.billNo,
                  displayUpper(line.toName),
                  rupees(line.actualPaise),
                  rupees(line.paidPaise),
                  rupees(
                    line.actualPaise > line.paidPaise
                        ? line.actualPaise - line.paidPaise
                        : 0,
                  ),
                ],
            ],
            headerStyle: _style(8.5, font: _bold),
            cellStyle: _style(9.5),
            headerDecoration: const pw.BoxDecoration(
              color: pdf.PdfColors.grey300,
            ),
            cellAlignments: {
              0: pw.Alignment.centerLeft,
              1: pw.Alignment.centerLeft,
              2: pw.Alignment.centerLeft,
              3: pw.Alignment.centerRight,
              4: pw.Alignment.centerRight,
              5: pw.Alignment.centerRight,
            },
            border: pw.TableBorder.all(
              color: pdf.PdfColors.grey500,
              width: 0.7,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: pdf.PdfColors.grey500, width: 0.7),
              color: pdf.PdfColors.grey200,
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Total (${invoice.billCount} bill${invoice.billCount == 1 ? '' : 's'})',
                  style: _style(11, font: _bold),
                ),
                pw.Text(
                  rupees(invoice.subtotalPaise),
                  style: _style(11, font: _bold),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'Amount in words: ${Money.amountInWords(invoice.subtotalPaise)}',
            style: _style(9.5, font: _italic),
          ),
          if (invoice.excludedPendingCount > 0) ...[
            pw.SizedBox(height: 6),
            pw.Text(
              '${invoice.excludedPendingCount} amount-pending bill(s) '
              'excluded — they will appear once priced.',
              style: _style(9, font: _italic, color: pdf.PdfColors.grey700),
            ),
          ],
          pw.SizedBox(height: 28),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Received by', style: _style(10)),
              pw.Text(
                'For ${displayUpper(businessName)}',
                style: _style(10, font: _bold),
              ),
            ],
          ),
        ],
      ),
    );
    return doc.save();
  }
}
