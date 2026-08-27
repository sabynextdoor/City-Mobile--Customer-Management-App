import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../models/customer.dart';
import '../models/service_record.dart';

class CsvExportService {
  static Future<String?> exportAll(List<Customer> customers, List<ServiceRecord> records) async {
    try {
      final rows = <List<String>>[
        ['Type', 'ID', 'Name', 'Phone', 'Address', 'Order Number', 'Service', 'Description', 'Device', 'Date', 'Amount', 'Status', 'Payment Status', 'Payment Method', 'Notes'],
      ];
      for (final c in customers) {
        rows.add(['Customer', c.customerId, c.name, c.phone, c.address, '', '', '', '', c.createdAt, '', '', '', '', '']);
      }
      for (final r in records) {
        rows.add(['Record', r.customerId, r.customerName, r.customerPhone, '', r.orderNumber, r.serviceUsed, r.serviceDescription, r.deviceModel, r.dateTaken, r.paymentAmount.toStringAsFixed(2), r.status, r.paymentStatus, r.paymentMethod, r.notes]);
      }
      final csv = const ListToCsvConverter().convert(rows);
      final dir = await getExternalStorageDirectory() ?? await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'citymobile_export.csv'));
      await file.writeAsString(csv);
      return file.path;
    } catch (e) {
      return null;
    }
  }
}

class JsonExportService {
  static String exportAll(List<Customer> customers, List<ServiceRecord> records) {
    return jsonEncode({
      'generated_at': DateTime.now().toIso8601String(),
      'customers': customers.map((c) => c.toMap()).toList(),
      'service_records': records.map((r) => r.toMap()).toList(),
    });
  }
}

class FileService {
  static Future<String?> saveToDownloads(String filename, String content) async {
    try {
      final dir = await getExternalStorageDirectory() ?? await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, filename));
      await file.writeAsString(content);
      return file.path;
    } catch (e) {
      return null;
    }
  }
}
