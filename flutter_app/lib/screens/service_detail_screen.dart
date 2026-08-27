import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/app_provider.dart';
import '../models/service_record.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/status_chip.dart';
import '../services/pdf_service.dart';
import 'package:printing/printing.dart';

class ServiceDetailScreen extends StatelessWidget {
  final String recordId;
  const ServiceDetailScreen({super.key, required this.recordId});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final r = p.recordById(recordId);
    if (r == null) {
      return Scaffold(appBar: AppBar(title: const Text('Repair Detail')),
        body: const Center(child: Text('Record not found')));
    }
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sc = AppColors.statusColor(r.status);

    return Scaffold(
      appBar: AppBar(
        title: Text(r.orderNumber, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            onPressed: () async {
              final pdf = await PdfService.generateInvoice(r);
              if (context.mounted) {
                await Printing.layoutPdf(onLayout: (format) => pdf.readAsBytesSync());
              }
            },
            icon: Icon(Icons.picture_as_pdf_rounded, size: 20, color: cs.onSurface),
          ),
          IconButton(
            onPressed: () async {
              final pdf = await PdfService.generateInvoice(r);
              if (context.mounted) {
                await Share.shareXFiles([XFile(pdf.path)], text: 'Invoice ${r.orderNumber}');
              }
            },
            icon: Icon(Icons.share_rounded, size: 20, color: cs.onSurface),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Status banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [sc.withOpacity(isDark ? 0.2 : 0.08), sc.withOpacity(isDark ? 0.05 : 0.03)],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: sc.withOpacity(0.2), width: 0.5),
            ),
            child: Row(children: [
              StatusChip(status: r.status),
              const Spacer(),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(Fmt.currency(r.paymentAmount), style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800, color: cs.onSurface, letterSpacing: -0.5,
                )),
                const SizedBox(height: 2),
                Text(r.paymentStatus, style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.paymentColor(r.paymentStatus),
                )),
              ]),
            ]),
          ),
          const SizedBox(height: 20),

          // Customer info
          _sectionTitle('Customer', cs),
          const SizedBox(height: 8),
          _card([
            _kv('Name', r.customerName, cs),
            _kv('Phone', r.customerPhone, cs),
            if (r.customerId.isNotEmpty) _kv('Customer ID', r.customerId, cs),
          ], isDark),

          const SizedBox(height: 16),
          _sectionTitle('Service Details', cs),
          const SizedBox(height: 8),
          _card([
            _kv('Service', r.serviceUsed, cs),
            if (r.serviceDescription.isNotEmpty) _kv('Description', r.serviceDescription, cs),
            if (r.deviceModel.isNotEmpty) _kv('Device', r.deviceModel, cs),
            _kv('Received', Fmt.dateTime(r.dateTaken), cs),
            if (r.dateDelivered.isNotEmpty) _kv('Delivered', Fmt.dateTime(r.dateDelivered), cs),
          ], isDark),

          const SizedBox(height: 16),
          _sectionTitle('Payment', cs),
          const SizedBox(height: 8),
          _card([
            _kv('Amount', Fmt.currency(r.paymentAmount), cs),
            _kv('Paid', Fmt.currency(r.totalPaid), cs),
            _kv('Balance', Fmt.currency(r.balance), cs),
            _kv('Method', r.paymentMethod, cs),
          ], isDark),

          if (r.notes.isNotEmpty) ...[
            const SizedBox(height: 16),
            _sectionTitle('Notes', cs),
            const SizedBox(height: 8),
            _card([Text(r.notes, style: TextStyle(fontSize: 13, color: cs.onSurface))], isDark),
          ],

          if (r.balance > 0) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _showAddPayment(context, p, r),
                icon: const Icon(Icons.payments_outlined, size: 18, color: AppColors.success),
                label: Text('Add Payment · ${Fmt.currency(r.balance)} due',
                    style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w700)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.success, width: 1),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  backgroundColor: AppColors.success.withOpacity(0.06),
                ),
              ),
            ),
          ],

          const SizedBox(height: 24),

          // Actions
          ..._actions(r, p, context, cs),

          if (r.status != 'Completed' && r.status != 'Cancelled') ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  final updated = r.copyWith(status: 'Cancelled');
                  await p.updateRecord(updated);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('Repair cancelled'), backgroundColor: AppColors.danger,
                    ));
                  }
                },
                icon: Icon(Icons.cancel_outlined, size: 18, color: AppColors.danger),
                label: Text('Cancel Repair', style: TextStyle(color: AppColors.danger)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.danger, width: 1),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],

          const SizedBox(height: 80),
        ]),
      ),
    );
  }

  List<Widget> _actions(ServiceRecord r, AppProvider p, BuildContext context, ColorScheme cs) {
    final actions = <Map<String,dynamic>>[];
    switch (r.status) {
      case 'Received': actions.add({'label': 'Start Service', 'icon': Icons.play_arrow_rounded, 'status': 'In Service', 'color': AppColors.info, 'gradient': AppColors.accentGradient}); break;
      case 'In Service': actions.add({'label': 'Mark Ready', 'icon': Icons.check_rounded, 'status': 'Ready', 'color': AppColors.warning, 'gradient': const LinearGradient(colors: [AppColors.warning, AppColors.warningLight])}); break;
      case 'Ready': actions.add({'label': 'Mark Completed', 'icon': Icons.done_all_rounded, 'status': 'Completed', 'color': AppColors.success, 'gradient': AppColors.successGradient}); break;
    }
    return actions.map((a) => Container(
      margin: const EdgeInsets.only(bottom: 8),
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: a['gradient'] as Gradient,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: (a['color'] as Color).withOpacity(0.3),
              blurRadius: 12, offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: () async {
            final updated = r.copyWith(status: a['status']);
            await p.updateRecord(updated);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('Status: ${a['status']}'),
                backgroundColor: a['color'] as Color,
              ));
            }
          },
          icon: Icon(a['icon'] as IconData, size: 20),
          label: Text(a['label'] as String),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            shadowColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    )).toList();
  }

  Widget _sectionTitle(String title, ColorScheme cs) {
    return Text(title, style: TextStyle(
      fontSize: 14, fontWeight: FontWeight.w700, color: cs.onSurface, letterSpacing: -0.3,
    ));
  }

  Widget _card(List<Widget> children, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: (isDark ? AppColors.darkBorder : AppColors.border).withOpacity(0.5),
          width: 0.5,
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _kv(String label, String value, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 100, child: Text(label, style: TextStyle(
          fontSize: 12, color: cs.onSurfaceVariant,
        ))),
        Expanded(child: Text(value, style: TextStyle(
          fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurface,
        ))),
      ]),
    );
  }

  Future<void> _showAddPayment(BuildContext context, AppProvider p, ServiceRecord r) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddPaymentSheet(record: r),
    );
  }
}

class _AddPaymentSheet extends StatefulWidget {
  final ServiceRecord record;
  const _AddPaymentSheet({required this.record});
  @override
  State<_AddPaymentSheet> createState() => _AddPaymentSheetState();
}

class _AddPaymentSheetState extends State<_AddPaymentSheet> {
  final _amountCtrl = TextEditingController();
  String _method = 'Cash';
  bool _saving = false;
  double _entered = 0;

  @override
  void dispose() { _amountCtrl.dispose(); super.dispose(); }

  void _update() {
    setState(() => _entered = double.tryParse(_amountCtrl.text) ?? 0);
  }

  Future<void> _save() async {
    if (_entered <= 0) return;
    setState(() => _saving = true);
    final p = context.read<AppProvider>();
    await p.addPayment(widget.record.id, _entered);
    setState(() => _saving = false);
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Payment recorded · ${Fmt.currency(_entered)}'),
        backgroundColor: AppColors.success,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final remaining = widget.record.balance;
    final newBalance = (remaining - _entered) < 0 ? 0.0 : remaining - _entered;
    final remainingFraction = remaining <= 0 ? 0.0 : (newBalance / remaining).clamp(0.0, 1.0);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(
            color: isDark ? AppColors.darkBorderLight : AppColors.border,
            borderRadius: BorderRadius.circular(2),
          ))),
          const SizedBox(height: 16),
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(isDark ? 0.15 : 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(widget.record.orderNumber, style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.success,
              )),
            ),
            const Spacer(),
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Icon(Icons.close_rounded, color: cs.onSurfaceVariant),
            ),
          ]),
          const SizedBox(height: 8),
          Text('Add Payment', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: cs.onSurface, letterSpacing: -0.5)),
          const SizedBox(height: 4),
          Text(widget.record.customerName, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),

          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                AppColors.primary.withOpacity(isDark ? 0.2 : 0.08),
                AppColors.accent.withOpacity(isDark ? 0.15 : 0.06),
              ]),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primary.withOpacity(0.2), width: 0.5),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Remaining Balance', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
              const SizedBox(height: 4),
              Text(Fmt.currency(remaining), style: TextStyle(
                fontSize: 26, fontWeight: FontWeight.w800, color: cs.onSurface, letterSpacing: -1,
              )),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: 1 - remainingFraction, minHeight: 6,
                backgroundColor: isDark ? AppColors.darkBorder : AppColors.border,
                borderRadius: BorderRadius.circular(3),
                valueColor: AlwaysStoppedAnimation(AppColors.success),
              ),
              const SizedBox(height: 10),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('After payment', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                Text(Fmt.currency(newBalance), style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w700,
                  color: newBalance <= 0 ? AppColors.success : AppColors.warning,
                )),
              ]),
            ]),
          ),

          const SizedBox(height: 16),
          TextFormField(
            controller: _amountCtrl, onChanged: (_) => _update(),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: cs.onSurface),
            decoration: InputDecoration(
              labelText: 'Amount Received (Rs.)',
              hintText: '0.00',
              prefixIcon: Icon(Icons.currency_rupee_rounded, color: cs.onSurfaceVariant, size: 20),
              suffixText: 'of ${Fmt.currency(remaining)} due',
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _method, isExpanded: true,
            style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
            decoration: InputDecoration(labelText: 'Payment Method'),
            items: ['Cash','UPI','Card','Bank Transfer','Credit'].map((e) =>
              DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) => setState(() => _method = v!),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity, height: 50,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppColors.successGradient,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: AppColors.success.withOpacity(0.3), blurRadius: 14, offset: const Offset(0, 5)),
                ],
              ),
              child: ElevatedButton(
                onPressed: (_saving || _entered <= 0) ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _saving
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Record Payment', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
