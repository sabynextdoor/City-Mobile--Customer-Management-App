import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../providers/app_provider.dart';
import '../models/customer.dart';
import '../models/service_record.dart';
import '../models/recharge.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/status_chip.dart';
import '../widgets/empty_state.dart';
import 'customer_detail_screen.dart';
import 'service_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_focusNode);
    });
  }

  final _focusNode = FocusNode();

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) setState(() => _query = v.trim().toLowerCase());
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final p = context.watch<AppProvider>();

    final customers = p.customers.where((c) =>
        c.name.toLowerCase().contains(_query) ||
        c.phone.contains(_query) ||
        c.customerId.toLowerCase().contains(_query)).toList();
    final repairs = p.records.where((r) =>
        r.customerName.toLowerCase().contains(_query) ||
        r.orderNumber.toLowerCase().contains(_query) ||
        r.deviceModel.toLowerCase().contains(_query) ||
        r.serviceUsed.toLowerCase().contains(_query)).toList();
    final recharges = p.recharges.where((r) =>
        r.customerName.toLowerCase().contains(_query) ||
        r.customerPhone.contains(_query) ||
        r.provider.toLowerCase().contains(_query)).toList();

    final searching = _query.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        title: Container(
          height: 44,
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(14),
          ),
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            autofocus: true,
            onChanged: _onChanged,
            style: TextStyle(fontSize: 15, color: cs.onSurface),
            decoration: InputDecoration(
              hintText: 'Search customers, repairs, recharges...',
              prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.textMuted),
              suffixIcon: _controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.textMuted),
                      onPressed: () { _controller.clear(); setState(() => _query = ''); },
                    )
                  : null,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
            ),
          ),
        ),
      ),
      body: searching
          ? ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              children: [
                if (customers.isNotEmpty) ...[
                  _sectionTitle('Customers (${customers.length})', cs),
                  ...customers.take(5).map((c) => _CustomerTile(customer: c)),
                ],
                if (repairs.isNotEmpty) ...[
                  _sectionTitle('Repairs (${repairs.length})', cs),
                  ...repairs.take(8).map((r) => _RepairTile(record: r)),
                ],
                if (recharges.isNotEmpty) ...[
                  _sectionTitle('Recharges (${recharges.length})', cs),
                  ...recharges.take(5).map((r) => _RechargeTile(recharge: r)),
                ],
                if (customers.isEmpty && repairs.isEmpty && recharges.isEmpty)
                  EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No results',
                    subtitle: 'Nothing matches "$_query"',
                  ),
              ],
            )
          : EmptyState(
              icon: Icons.travel_explore_rounded,
              title: 'Search everything',
              subtitle: 'Find any customer, repair, or recharge across your business.',
            ),
    );
  }

  Widget _sectionTitle(String t, ColorScheme cs) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 18, 0, 8),
    child: Text(t, style: TextStyle(
      fontSize: 13, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant, letterSpacing: 0.3,
    )),
  );
}

class _CustomerTile extends StatelessWidget {
  final Customer customer;
  const _CustomerTile({required this.customer});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: (isDark ? AppColors.darkBorder : AppColors.border).withOpacity(0.5), width: 0.5),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: isDark ? 0.15 : 0.08),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Center(child: Text(customer.name.isNotEmpty ? customer.name[0].toUpperCase() : '?',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.primary))),
        ),
        title: Text(customer.name, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
        subtitle: Text(customer.phone, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
        trailing: Text(customer.customerId, style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
        onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => CustomerDetailScreen(customerId: customer.id),
        )),
      ),
    );
  }
}

class _RepairTile extends StatelessWidget {
  final ServiceRecord record;
  const _RepairTile({required this.record});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: (isDark ? AppColors.darkBorder : AppColors.border).withOpacity(0.5), width: 0.5),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: AppColors.statusColor(record.status).withValues(alpha: isDark ? 0.15 : 0.08),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(Icons.handyman_rounded, size: 18, color: AppColors.statusColor(record.status)),
        ),
        title: Text(record.customerName, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
        subtitle: Text(record.orderNumber, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
        trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(Fmt.currency(record.paymentAmount), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: cs.onSurface)),
          const SizedBox(height: 2),
          StatusChip(status: record.status, compact: true),
        ]),
        onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => ServiceDetailScreen(recordId: record.id),
        )),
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
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: (isDark ? AppColors.darkBorder : AppColors.border).withOpacity(0.5), width: 0.5),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: isDark ? 0.15 : 0.08),
            borderRadius: BorderRadius.circular(11),
          ),
          child: const Icon(Icons.sim_card_rounded, size: 18, color: AppColors.accent),
        ),
        title: Text(recharge.customerName, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
        subtitle: Text('${recharge.provider} · ${recharge.customerPhone}', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
        trailing: Text(Fmt.currency(recharge.amount), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: cs.onSurface)),
      ),
    );
  }
}
