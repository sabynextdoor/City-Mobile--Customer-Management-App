import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:printing/printing.dart';
import '../providers/app_provider.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../services/export_service.dart';
import '../services/pdf_service.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final s = p.stats;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final today = DateTime.now();
    final thisMonth = p.records.where((r) {
      final d = DateTime.tryParse(r.dateTaken);
      return d != null && d.month == today.month && d.year == today.year;
    }).toList();
    final thisYear = p.records.where((r) {
      final d = DateTime.tryParse(r.dateTaken);
      return d != null && d.year == today.year;
    }).toList();
    final monthRevenue = thisMonth.fold<double>(0, (sum, r) => sum + r.paymentAmount);
    final yearRevenue = thisYear.fold<double>(0, (sum, r) => sum + r.paymentAmount);
    final completedCount = p.records.where((r) => r.status == 'Completed').length;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Reports & Analytics', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: cs.onSurface, letterSpacing: -0.5)),
        const SizedBox(height: 4),
        Text('Track your business performance', style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
        const SizedBox(height: 24),

        // Stats
        _stat('Total Customers', '${s['totalCustomers'] ?? 0}', Icons.people_rounded, AppColors.primary),
        _stat('Total Repairs', '${s['totalServices'] ?? 0}', Icons.handyman_rounded, AppColors.accent),
        _stat('Completed', '$completedCount', Icons.check_circle_rounded, AppColors.success),
        _stat('Total Revenue', Fmt.currency((s['totalRevenue'] ?? 0).toDouble()), Icons.account_balance_wallet_rounded, AppColors.success),
        _stat('Outstanding', Fmt.currency((s['outstandingPayments'] ?? 0).toDouble()), Icons.payments_rounded, AppColors.danger),
        _stat('This Month', Fmt.currency(monthRevenue), Icons.calendar_month_rounded, AppColors.primary),
        _stat('This Year', Fmt.currency(yearRevenue), Icons.date_range_rounded, AppColors.accent),

        const SizedBox(height: 24),

        // Export section
        Text('Export Data', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: cs.onSurface)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _exportCard('CSV Export', Icons.table_chart_rounded, AppColors.accent, cs, isDark, () async {
            final path = await CsvExportService.exportAll(p.customers, p.records);
            if (context.mounted && path != null) {
              await Share.shareXFiles([XFile(path)]);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('CSV exported'), backgroundColor: AppColors.success));
            }
          })),
          const SizedBox(width: 12),
          Expanded(child: _exportCard('JSON Export', Icons.code_rounded, AppColors.primary, cs, isDark, () async {
            final json = JsonExportService.exportAll(p.customers, p.records);
            final path = await FileService.saveToDownloads('citymobile_export.json', json);
            if (context.mounted && path != null) {
              await Share.shareXFiles([XFile(path)]);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('JSON exported'), backgroundColor: AppColors.success));
            }
          })),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _exportCard('PDF Report', Icons.picture_as_pdf_rounded, AppColors.danger, cs, isDark, () async {
            final file = await PdfService.generateBusinessReport(
              records: p.records,
              totalCustomers: p.customers.length,
              rechargeCount: p.recharges.length,
              rechargeRevenue: (s['rechargeRevenue'] ?? 0).toDouble(),
            );
            if (context.mounted) {
              await Printing.layoutPdf(onLayout: (format) => file.readAsBytesSync());
            }
          })),
          const SizedBox(width: 12),
          Expanded(child: _exportCard('Share PDF', Icons.publish_rounded, AppColors.warning, cs, isDark, () async {
            final file = await PdfService.generateBusinessReport(
              records: p.records,
              totalCustomers: p.customers.length,
              rechargeCount: p.recharges.length,
              rechargeRevenue: (s['rechargeRevenue'] ?? 0).toDouble(),
            );
            if (context.mounted) {
              await Share.shareXFiles([XFile(file.path)], text: 'City Mobile Business Report');
            }
          })),
        ]),
        const SizedBox(height: 80),
      ]),
    );
  }

  Widget _stat(String label, String value, IconData icon, Color color) {
    return Builder(builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final cs = Theme.of(context).colorScheme;
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: (isDark ? AppColors.darkBorder : AppColors.border).withOpacity(0.5), width: 0.5),
          boxShadow: [
            BoxShadow(
              color: (isDark ? Colors.black : AppColors.primary).withOpacity(isDark ? 0.2 : 0.03),
              blurRadius: 8, offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(isDark ? 0.15 : 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
              const SizedBox(height: 2),
              Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: cs.onSurface, letterSpacing: -0.3)),
            ],
          )),
        ]),
      );
    });
  }

  Widget _exportCard(String label, IconData icon, Color color, ColorScheme cs, bool isDark, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2), width: 1),
        ),
        child: Column(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 22, color: color),
          ),
          const SizedBox(height: 10),
          Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
        ]),
      ),
    );
  }
}
