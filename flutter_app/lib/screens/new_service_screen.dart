import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/customer.dart';
import '../models/service_record.dart';
import '../theme/app_colors.dart';
import '../motion/premium_widgets.dart';

class NewServiceScreen extends StatefulWidget {
  const NewServiceScreen({super.key});
  @override
  State<NewServiceScreen> createState() => _NewServiceScreenState();
}

class _NewServiceScreenState extends State<NewServiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _serviceCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _deviceCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _paymentMethod = 'Cash';
  String _status = 'Received';
  bool _submitting = false;
  String _customerId = '';
  String _orderNumber = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initIds());
  }

  Future<void> _initIds() async {
    if (!mounted) return;
    final p = context.read<AppProvider>();
    _customerId = await p.genCustomerId();
    _orderNumber = await p.genOrderNumber();
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _phoneCtrl.dispose(); _addressCtrl.dispose();
    _serviceCtrl.dispose(); _descCtrl.dispose(); _deviceCtrl.dispose();
    _amountCtrl.dispose(); _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final p = context.read<AppProvider>();

    Customer? existing;
    for (final c in p.customers) {
      if (c.phone == _phoneCtrl.text.trim()) { existing = c; break; }
    }
    if (existing == null) {
      final nc = Customer(customerId: _customerId, name: _nameCtrl.text.trim(), phone: _phoneCtrl.text.trim(), address: _addressCtrl.text.trim());
      await p.addCustomer(nc);
      final matching = p.customers.where((c) => c.phone == _phoneCtrl.text.trim()).toList();
      if (matching.isNotEmpty) existing = matching.first;
    }

    if (existing == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Could not link customer. Please try again.'),
          backgroundColor: AppColors.danger,
        ));
      }
      setState(() => _submitting = false);
      return;
    }

    final amount = double.tryParse(_amountCtrl.text) ?? 0;
    final record = ServiceRecord(
      orderNumber: _orderNumber,
      customerId: existing.id,
      customerName: _nameCtrl.text.trim(),
      customerPhone: _phoneCtrl.text.trim(),
      serviceUsed: _serviceCtrl.text.trim(),
      serviceDescription: _descCtrl.text.trim(),
      deviceModel: _deviceCtrl.text.trim(),
      paymentAmount: amount,
      paymentStatus: amount > 0 ? 'Paid' : 'Pending',
      paymentMethod: _paymentMethod,
      status: _status,
      notes: _notesCtrl.text.trim(),
    );
    await p.addRecord(record);
    if (!mounted) return;
    setState(() => _submitting = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Repair ${record.orderNumber} created'),
      backgroundColor: AppColors.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(20),
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Repair'),
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        surfaceTintColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Order badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.receipt_long_rounded, size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Text('$_orderNumber  ·  $_customerId', style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary,
                )),
              ]),
            ),
            const SizedBox(height: 24),

            _section('Customer Information'),
            _field(_nameCtrl, 'Customer Name *'),
            _field(_phoneCtrl, 'Phone Number *', keyboard: TextInputType.phone),
            _field(_addressCtrl, 'Address'),

            const SizedBox(height: 20),
            _section('Service Details'),
            _field(_serviceCtrl, 'Service *'),
            _field(_descCtrl, 'Description', maxLines: 2),
            _field(_deviceCtrl, 'Device / Model'),

            const SizedBox(height: 20),
            _section('Payment & Status'),
            _field(_amountCtrl, 'Amount (Rs.)', keyboard: TextInputType.number),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: _drop('Method', _paymentMethod, ['Cash','UPI','Card','Bank Transfer','Credit'], (v) => setState(() => _paymentMethod = v!))),
              const SizedBox(width: 12),
              Expanded(child: _drop('Status', _status, ['Received','In Service','Ready','Completed'], (v) => setState(() => _status = v!))),
            ]),

            const SizedBox(height: 20),
            _field(_notesCtrl, 'Notes', maxLines: 2),

            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity, height: 50,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4)),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _submitting
                      ? const ButtonSpinner()
                      : const Text('Create Repair', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
            const SizedBox(height: 80),
          ]),
        ),
      ),
    );
  }

  Widget _section(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(t, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 0.3)),
  );

  Widget _field(TextEditingController c, String label, {TextInputType? keyboard, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c, keyboardType: keyboard, maxLines: maxLines,
        validator: label.contains('*') ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null : null,
        style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  Widget _drop(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      value: value, isExpanded: true,
      style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
      decoration: InputDecoration(labelText: label),
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
    );
  }
}
