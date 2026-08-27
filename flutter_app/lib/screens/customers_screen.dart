import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/customer.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/skeleton_loader.dart';
import 'customer_detail_screen.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});
  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final _searchCtrl = TextEditingController();
  String _sortBy = 'date';
  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  List<Customer> _filtered(List<Customer> all) {
    final q = _searchCtrl.text.toLowerCase();
    var list = q.isEmpty ? List<Customer>.from(all) : all.where((c) =>
      c.customerId.toLowerCase().contains(q) ||
      c.name.toLowerCase().contains(q) ||
      c.phone.contains(q)
    ).toList();
    switch (_sortBy) {
      case 'name': list.sort((a,b) => a.name.compareTo(b.name)); break;
      case 'id': list.sort((a,b) => a.customerId.compareTo(b.customerId)); break;
      default: list.sort((a,b) => b.createdAt.compareTo(a.createdAt)); break;
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final list = _filtered(p.customers);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
        child: Text('Customers', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: cs.onSurface, letterSpacing: -0.5)),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Text('${p.customers.length} total customers', style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
      ),
      // Search
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: TextField(
          controller: _searchCtrl, onChanged: (_) => setState(() {}),
          style: TextStyle(fontSize: 14, color: cs.onSurface),
          decoration: InputDecoration(
            hintText: 'Search by name, ID, phone...',
            prefixIcon: Icon(Icons.search_rounded, size: 20, color: AppColors.textMuted),
            suffixIcon: _searchCtrl.text.isNotEmpty ? IconButton(
              icon: Icon(Icons.close_rounded, size: 18, color: AppColors.textMuted),
              onPressed: () { _searchCtrl.clear(); setState(() {}); },
            ) : null,
          ),
        ),
      ),
      // Sort chips
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(children: [
          _sortChip('date', 'Recent'),
          const SizedBox(width: 8),
          _sortChip('name', 'Name'),
          const SizedBox(width: 8),
          _sortChip('id', 'ID'),
        ]),
      ),
      const SizedBox(height: 12),
      // List
      Expanded(child: p.loading
          ? ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: 4,
              itemBuilder: (_, __) => const SkeletonCard(),
            )
          : list.isEmpty
              ? EmptyState(
                  icon: Icons.people_outline_rounded,
                  title: 'No customers found',
                  subtitle: _searchCtrl.text.isNotEmpty
                      ? 'Try a different search term'
                      : 'Customers will appear here when you create repairs.',
                )
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () => p.loadAll(),
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    itemCount: list.length,
                    itemBuilder: (ctx, i) => _CustomerTile(customer: list[i], provider: p),
                  ),
                )),
    ]);
  }

  Widget _sortChip(String value, String label) {
    final sel = _sortBy == value;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => setState(() => _sortBy = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: sel
              ? AppColors.primary.withOpacity(isDark ? 0.15 : 0.08)
              : (isDark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: TextStyle(
          fontSize: 12, fontWeight: FontWeight.w600,
          color: sel ? AppColors.primary : Theme.of(context).colorScheme.onSurfaceVariant,
        )),
      ),
    );
  }
}

class _CustomerTile extends StatelessWidget {
  final Customer customer;
  final AppProvider provider;
  const _CustomerTile({required this.customer, required this.provider});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final stats = provider.customerStats(customer.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: isDark ? AppColors.darkCard : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => CustomerDetailScreen(customerId: customer.id),
          )),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: (isDark ? AppColors.darkBorder : AppColors.border).withOpacity(0.5),
                width: 0.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: (isDark ? Colors.black : AppColors.primary).withOpacity(isDark ? 0.2 : 0.03),
                  blurRadius: 8, offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    customer.name.isNotEmpty ? customer.name[0].toUpperCase() : '?',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(customer.name, style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600, color: cs.onSurface,
                  ), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Row(children: [
                    Icon(Icons.phone_rounded, size: 12, color: AppColors.textMuted),
                    const SizedBox(width: 4),
                    Text(customer.phone, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                  ]),
                  const SizedBox(height: 4),
                  Row(children: [
                    Text(customer.customerId, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.primary)),
                    Text(' · ', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                    Text('${stats['total']} repairs', style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                  ]),
                ],
              )),
              Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.textMuted),
            ]),
          ),
        ),
      ),
    );
  }
}
