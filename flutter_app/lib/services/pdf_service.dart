import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../models/service_record.dart';
import '../models/shop_settings.dart';
import '../services/database_service.dart';

class PdfService {
  static Future<File> generateInvoice(ServiceRecord record) async {
    final pdf = pw.Document();
    final settings = await DatabaseService().getShopSettings();

    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      build: (context) => [
        _buildHeader(settings),
        pw.SizedBox(height: 20),
        _buildInvoiceInfo(record),
        pw.SizedBox(height: 20),
        _buildServiceTable(record),
        pw.SizedBox(height: 20),
        _buildPaymentSection(record),
        if (record.notes.isNotEmpty) ...[
          pw.SizedBox(height: 16),
          _buildNotes(record),
        ],
        pw.SizedBox(height: 30),
        _buildFooter(settings),
      ],
    ));

    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'invoice_${record.orderNumber}.pdf'));
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  static pw.Widget _buildHeader(ShopSettings s) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(s.shopName.isNotEmpty ? s.shopName : 'CITY MOBILE',
          style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
        if (s.ownerName.isNotEmpty) pw.Text(s.ownerName, style: pw.TextStyle(fontSize: 11)),
        if (s.address.isNotEmpty) pw.Text(s.address, style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
        if (s.phoneNumber.isNotEmpty) pw.Text('Phone: ${s.phoneNumber}', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
        if (s.email.isNotEmpty) pw.Text('Email: ${s.email}', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
        if (s.gstin.isNotEmpty) pw.Text('GSTIN: ${s.gstin}', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
        pw.Divider(thickness: 1),
      ],
    );
  }

  static pw.Widget _buildInvoiceInfo(ServiceRecord r) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _kv('Invoice No:', r.orderNumber),
              _kv('Date:', r.dateTaken.split('T').first),
              _kv('Status:', r.status),
            ],
          ),
        ),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _kv('Customer:', r.customerName),
              _kv('Phone:', r.customerPhone),
              if (r.customerId.isNotEmpty) _kv('ID:', r.customerId),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _kv(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(children: [
        pw.Text(label, style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
        pw.SizedBox(width: 6),
        pw.Text(value, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
      ]),
    );
  }

  static pw.Widget _buildServiceTable(ServiceRecord r) {
    return pw.TableHelper.fromTextArray(
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
      cellStyle: const pw.TextStyle(fontSize: 10),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
      headerAlignment: pw.Alignment.centerLeft,
      cellAlignment: pw.Alignment.centerLeft,
      headers: ['Item', 'Details'],
      data: [
        ['Service', r.serviceUsed],
        if (r.serviceDescription.isNotEmpty) ['Description', r.serviceDescription],
        if (r.deviceModel.isNotEmpty) ['Device', r.deviceModel],
      ],
    );
  }

  static pw.Widget _buildPaymentSection(ServiceRecord r) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pw.Container(
          width: 200,
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300)),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _kv('Amount:', 'Rs. ${r.paymentAmount.toStringAsFixed(2)}'),
              _kv('Paid:', 'Rs. ${r.totalPaid.toStringAsFixed(2)}'),
              _kv('Balance:', 'Rs. ${r.balance.toStringAsFixed(2)}'),
              pw.Divider(),
              _kv('Method:', r.paymentMethod),
              _kv('Payment Status:', r.paymentStatus),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildNotes(ServiceRecord r) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Notes', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
        pw.SizedBox(height: 4),
        pw.Text(r.notes, style: pw.TextStyle(fontSize: 10)),
      ],
    );
  }

  static pw.Widget _buildFooter(ShopSettings s) {
    return pw.Column(
      children: [
        pw.Divider(thickness: 0.5),
        pw.SizedBox(height: 8),
        pw.Text(s.invoiceFooterMessage, style: pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
        if (s.termsAndConditions.isNotEmpty) ...[
          pw.SizedBox(height: 8),
          pw.Text(s.termsAndConditions, style: pw.TextStyle(fontSize: 8, color: PdfColors.grey500)),
        ],
      ],
    );
  }

  static Future<File> generateBusinessReport({
    required List<ServiceRecord> records,
    required int totalCustomers,
    required int rechargeCount,
    required double rechargeRevenue,
  }) async {
    final pdf = pw.Document();
    final settings = await DatabaseService().getShopSettings();

    final completed = records.where((r) => r.status == 'Completed').length;
    final active = records.where((r) => r.status != 'Completed' && r.status != 'Cancelled').length;
    final totalRevenue = records.fold<double>(0, (s, r) => s + r.totalPaid);
    final outstanding = records.fold<double>(0, (s, r) => s + r.balance);

    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      build: (context) => [
        _buildHeader(settings),
        pw.SizedBox(height: 16),
        pw.Text('Business Summary Report', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 4),
        pw.Text('Generated: ${DateTime.now().toIso8601String().split('T').first}',
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
        pw.SizedBox(height: 16),
        pw.TableHelper.fromTextArray(
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
          cellStyle: const pw.TextStyle(fontSize: 10),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.indigo100),
          cellAlignment: pw.Alignment.centerLeft,
          headers: ['Metric', 'Value'],
          data: [
            ['Total Customers', '$totalCustomers'],
            ['Total Repairs', '${records.length}'],
            ['Active Repairs', '$active'],
            ['Completed Repairs', '$completed'],
            ['Total Revenue', 'Rs. ${totalRevenue.toStringAsFixed(0)}'],
            ['Outstanding Balance', 'Rs. ${outstanding.toStringAsFixed(0)}'],
            ['Recharge Transactions', '$rechargeCount'],
            ['Recharge Revenue', 'Rs. ${rechargeRevenue.toStringAsFixed(0)}'],
          ],
        ),
        pw.SizedBox(height: 20),
        pw.Text('Service Log', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 8),
        pw.Table.fromTextArray(
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
          cellStyle: const pw.TextStyle(fontSize: 9),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
          cellAlignment: pw.Alignment.centerLeft,
          columnWidths: {
            0: const pw.FlexColumnWidth(1.1),
            1: const pw.FlexColumnWidth(1.4),
            2: const pw.FlexColumnWidth(1.2),
            3: const pw.FlexColumnWidth(0.9),
            4: const pw.FlexColumnWidth(1.1),
          },
          headers: ['Order', 'Customer', 'Device / Service', 'Status', 'Balance'],
          data: records.map((r) => [
            r.orderNumber,
            r.customerName,
            '${r.deviceModel}\n${r.serviceUsed}',
            r.status,
            'Rs. ${r.balance.toStringAsFixed(0)}',
          ]).toList(),
        ),
        pw.SizedBox(height: 30),
        _buildFooter(settings),
      ],
    ));

    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'business_report_${DateTime.now().millisecondsSinceEpoch}.pdf'));
    await file.writeAsBytes(await pdf.save());
    return file;
  }
}
