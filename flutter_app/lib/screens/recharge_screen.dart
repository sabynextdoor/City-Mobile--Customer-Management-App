import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/recharge.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/status_chip.dart';
import '../widgets/empty_state.dart';
import '../widgets/skeleton_loader.dart';

class RechargeScreen extends StatefulWidget {
  const RechargeScreen({super.key});
  @override
  State<RechargeScreen> createState() => _RechargeScreenState();
}

class _RechargeScreenState extends State<RechargeScreen> {
  final _searchCtrl = TextEditingController();
  String _filter = 'All';
  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  List<Recharge> _filtered() {
    final p = context.read<AppProvider>();
    final q = _searchCtrl.text.toLowerCase();
    var list = p.recharges.where((r) {
      final matchFilter = _filter == 'All' || r.status == _filter;
      final matchSearch = q.isEmpty ||
          r.customerName.toLowerCase().contains(q) ||
          r.customerPhone.contains(q) ||
          r.provider.toLowerCase().contains(q);
      return matchFilter && matchSearch;
    }).toList();
    list.sort((a, b) => b.dateTaken.compareTo(a.dateTaken));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final list = _filtered();
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final total = p.recharges.fold<double>(0, (s, r) => s + r.amount);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
        child: Row(children: [
          Expanded(child: Text('Recharges', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: cs.onSurface, letterSpacing: -0.5))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(isDark ? 0.15 : 0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(Fmt.currency(total), style: TextStyle(
              fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.accent,
            )),
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: Text('${p.recharges.length} transactions', style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: TextField(
          controller: _searchCtrl, onChanged: (_) => setState(() {}),
          style: TextStyle(fontSize: 14, color: cs.onSurface),
          decoration: InputDecoration(
            hintText: 'Search customer, phone, provider...',
            prefixIcon: Icon(Icons.search_rounded, size: 20, color: AppColors.textMuted),
            suffixIcon: _searchCtrl.text.isNotEmpty ? IconButton(
              icon: Icon(Icons.close_rounded, size: 18, color: AppColors.textMuted),
              onPressed: () { _searchCtrl.clear(); setState(() {}); },
            ) : null,
          ),
        ),
      ),
      SizedBox(
        height: 34,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: 6,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (ctx, i) {
            final f = ['All','Success','Pending','Failed','Refunded'][i % 5];
            final sel = _filter == f;
            return GestureDetector(
              onTap: () => setState(() => _filter = f),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: sel && f != 'All'
                      ? AppColors.statusColor(f == 'Success' ? 'Completed' : f == 'Failed' ? 'Cancelled' : 'Ready').withOpacity(isDark ? 0.15 : 0.08)
                      : sel ? AppColors.primary.withOpacity(isDark ? 0.15 : 0.08)
                        : (isDark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(f, style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600,
                  color: sel && f != 'All'
                      ? AppColors.statusColor(f == 'Success' ? 'Completed' : f == 'Failed' ? 'Cancelled' : 'Ready')
                      : sel ? AppColors.primary : cs.onSurfaceVariant,
                )),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 12),
      Expanded(child: p.loading
          ? ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: 4,
              itemBuilder: (_, __) => const SkeletonCard(),
            )
          : list.isEmpty
              ? EmptyState(
                  icon: Icons.sim_card_outlined,
                  title: 'No recharge records',
                  subtitle: _searchCtrl.text.isNotEmpty
                      ? 'Try a different search term'
                      : 'Record mobile recharges you do for your customers.',
                  actionLabel: 'Add Recharge',
                  onAction: () => _showAddSheet(context),
                )
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () => p.loadAll(),
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    itemCount: list.length,
                    itemBuilder: (ctx, i) => _RechargeTile(recharge: list[i]),
                  ),
                )),
    ]);
  }

  Future<void> _showAddSheet(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AddRechargeSheet(),
    );
  }
}

class _AddRechargeSheet extends StatefulWidget {
  const _AddRechargeSheet();
  @override
  State<_AddRechargeSheet> createState() => _AddRechargeSheetState();
}

class _AddRechargeSheetState extends State<_AddRechargeSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _planCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _validityCtrl = TextEditingController();
  final _txnCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _provider = 'Jio';
  String _type = 'Prepaid';
  String _status = 'Success';
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose(); _phoneCtrl.dispose(); _planCtrl.dispose();
    _amountCtrl.dispose(); _validityCtrl.dispose(); _txnCtrl.dispose(); _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final p = context.read<AppProvider>();
    final amount = double.tryParse(_amountCtrl.text) ?? 0;
    final r = Recharge(
      customerName: _nameCtrl.text.trim(),
      customerPhone: _phoneCtrl.text.trim(),
      provider: _provider,
      type: _type,
      planName: _planCtrl.text.trim(),
      amount: amount,
      validity: _validityCtrl.text.trim(),
      transactionId: _txnCtrl.text.trim(),
      status: _status,
      notes: _notesCtrl.text.trim(),
    );
    await p.addRecharge(r);
    setState(() => _saving = false);
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Recharge recorded'), backgroundColor: AppColors.success,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(
                color: isDark ? AppColors.darkBorderLight : AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ))),
              const SizedBox(height: 16),
              Text('Add Recharge', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: cs.onSurface)),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: _field(_nameCtrl, 'Customer Name *')),
                const SizedBox(width: 12),
                Expanded(child: _field(_phoneCtrl, 'Phone *', keyboard: TextInputType.phone)),
              ]),
              _field(_planCtrl, 'Plan Name'),
              Row(children: [
                Expanded(child: _field(_amountCtrl, 'Amount (Rs.) *', keyboard: TextInputType.number)),
                const SizedBox(width: 12),
                Expanded(child: _field(_validityCtrl, 'Validity')),
              ]),
              Row(children: [
                Expanded(child: _drop('Provider', _provider, ['Jio','Airtel','Vi','BSNL','Other'], (v) => setState(() => _provider = v!))),
                const SizedBox(width: 12),
                Expanded(child: _drop('Type', _type, ['Prepaid','Postpaid','Data Recharge','Talktime Recharge','Subscription'], (v) => setState(() => _type = v!))),
              ]),
              Row(children: [
                Expanded(child: _field(_txnCtrl, 'Transaction ID')),
                const SizedBox(width: 12),
                Expanded(child: _drop('Status', _status, ['Success','Pending','Failed','Refunded'], (v) => setState(() => _status = v!))),
              ]),
              _field(_notesCtrl, 'Notes', maxLines: 2),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity, height: 50,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ElevatedButton(
                    onPressed: _saving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _saving
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Save Recharge', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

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
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: value, isExpanded: true,
        style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
        decoration: InputDecoration(labelText: label),
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, overflow: TextOverflow.ellipsis))).toList(),
        onChanged: onChanged,
      ),
    );
  }
}

class _RechargeTile extends StatelessWidget {
  final Recharge recharge;
  const _RechargeTile({required this.recharge});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final providerColor = _providerColor(recharge.provider);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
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
            color: providerColor.withOpacity(isDark ? 0.15 : 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(child: Text(recharge.provider[0], style: TextStyle(
            fontSize: 16, fontWeight: FontWeight.w700, color: providerColor,
          ))),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(recharge.customerName, style: TextStyle(
              fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface,
            ), maxLines: 1, overflow: TextOverflow.ellipsis)),
            StatusChip(status: recharge.status == 'Success' ? 'Paid' : recharge.status, compact: true),
          ]),
          const SizedBox(height: 2),
          Text('Phone: ${recharge.customerPhone}', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
          const SizedBox(height: 4),
          Text('${recharge.provider} · ${recharge.type}${recharge.planName.isNotEmpty ? ' · ${recharge.planName}' : ''}', style: TextStyle(
            fontSize: 12, color: AppColors.textMuted,
          ), maxLines: 1, overflow: TextOverflow.ellipsis),
        ])),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(Fmt.currency(recharge.amount), style: TextStyle(
            fontSize: 14, fontWeight: FontWeight.w700, color: cs.onSurface, letterSpacing: -0.3,
          )),
          const SizedBox(height: 2),
          Text(Fmt.shortDate(recharge.dateTaken), style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
        ]),
      ]),
    );
  }

  Color _providerColor(String provider) {
    switch (provider) {
      case 'Jio': return const Color(0xFF0A66C2);
      case 'Airtel': return const Color(0xFFE50000);
      case 'Vi': return const Color(0xFF9B1C9D);
      case 'BSNL': return const Color(0xFF0066B3);
      default: return AppColors.primary;
    }
  }
}
